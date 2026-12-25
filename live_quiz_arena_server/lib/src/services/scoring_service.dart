import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

class ScoringService {
  static const int basePoints = 100;
  static const int maximumSpeedBonus = 50;

  /// Calculates base score, speed bonus, and total score for an answer.
  ///
  /// Uses the configured [basePoints] (from `question.points`), clamped to 0+
  /// so custom point values and 0-point practice questions are respected.
  static ({int baseScore, int speedBonus, int totalScore, int elapsedMs})
  calculateScore({
    required int basePoints,
    required bool isCorrect,
    required int timeLimitSeconds,
    required int elapsedMs,
  }) {
    final totalMs = timeLimitSeconds > 0 ? timeLimitSeconds * 1000 : 0;
    final clampedElapsedMs = totalMs > 0 ? elapsedMs.clamp(0, totalMs) : 0;
    final remainingMs = totalMs > 0
        ? (totalMs - clampedElapsedMs).clamp(0, totalMs)
        : 0;

    final speedBonus = isCorrect && totalMs > 0
        ? (maximumSpeedBonus * remainingMs ~/ totalMs)
        : 0;
    final normalizedBase = basePoints >= 0 ? basePoints : 0;
    final earnedBase = isCorrect ? normalizedBase : 0;

    return (
      baseScore: earnedBase,
      speedBonus: speedBonus,
      totalScore: earnedBase + speedBonus,
      elapsedMs: clampedElapsedMs,
    );
  }

  /// Determines whether a participant is allowed to view a question's answer
  /// reveal without prematurely exposing answers or ending the global question.
  static bool canRevealQuestion({
    required bool questionEnded,
    required bool quizEnded,
    required bool hasSubmittedAnswer,
    required bool progressCompleted,
    required bool progressPastQuestion,
    required bool isCurrentQuestionExpired,
  }) {
    return questionEnded ||
        quizEnded ||
        hasSubmittedAnswer ||
        progressCompleted ||
        progressPastQuestion ||
        isCurrentQuestionExpired;
  }

  Future<void> submitAnswer(
    Session session, {
    required int roomId,
    required int quizId,
    required int questionId,
    required int participantId,
    required String sessionToken,
    required int selectedOptionIndex,
  }) async {
    final now = DateTime.now().toUtc();

    try {
      await session.db.transaction((transaction) async {
        // Row-level lock serializes concurrent submissions by the same
        // participant, preventing lost updates on participant.score and
        // duplicate-answer races.
        final participant = await Participant.db.findById(
          session,
          participantId,
          transaction: transaction,
          lockMode: LockMode.forUpdate,
        );

        final room = await Room.db.findById(
          session,
          roomId,
          transaction: transaction,
        );

        final validParticipantToken =
            participant != null && participant.sessionToken == sessionToken;
        final validHostToken =
            participant != null &&
            room != null &&
            participant.isHost &&
            room.hostParticipantId == participant.id &&
            room.hostToken == sessionToken;

        if (participant == null ||
            participant.roomId != roomId ||
            sessionToken.isEmpty ||
            (!validParticipantToken && !validHostToken)) {
          throw StateError('Participant authentication failed.');
        }

        final quiz = await Quiz.db.findById(
          session,
          quizId,
          transaction: transaction,
        );

        if (quiz == null ||
            quiz.roomId != roomId ||
            quiz.status != 'inProgress') {
          throw StateError('This quiz is not currently active.');
        }

        final progress = await ParticipantQuizProgress.db.findFirstRow(
          session,
          where: (p) =>
              p.quizId.equals(quizId) & p.participantId.equals(participantId),
          transaction: transaction,
        );

        if (progress == null ||
            progress.isCompleted ||
            progress.currentQuestionId != questionId) {
          throw StateError('This is not your current question.');
        }

        final question = await Question.db.findById(
          session,
          questionId,
          transaction: transaction,
        );

        if (question == null ||
            question.quizId != quizId ||
            question.roomId != roomId) {
          throw StateError('Question not found.');
        }

        if (selectedOptionIndex < 0 ||
            selectedOptionIndex >= question.options.length) {
          throw ArgumentError('Invalid answer option.');
        }

        final startedAt = progress.questionStartedAt;
        final deadline = progress.questionEndsAt;

        if (startedAt == null ||
            deadline == null ||
            !now.isBefore(deadline.toUtc())) {
          throw StateError('Your answer submission deadline has passed.');
        }

        final existing = await Answer.db.findFirstRow(
          session,
          where: (a) =>
              a.quizId.equals(quizId) &
              a.questionId.equals(questionId) &
              a.participantId.equals(participantId),
          transaction: transaction,
        );

        if (existing != null) {
          throw StateError('You have already submitted an answer.');
        }

        final correct =
            question.correctOptionIndex != null &&
            selectedOptionIndex == question.correctOptionIndex;

        final rawElapsedMs = now.difference(startedAt.toUtc()).inMilliseconds;
        final score = calculateScore(
          basePoints: question.points,
          isCorrect: correct,
          timeLimitSeconds: question.timeLimitSeconds,
          elapsedMs: rawElapsedMs,
        );

        await Answer.db.insertRow(
          session,
          Answer(
            quizId: quizId,
            roomId: roomId,
            questionId: questionId,
            participantId: participantId,
            selectedOptionIndex: selectedOptionIndex,
            isCorrect: correct,
            baseScore: score.baseScore,
            speedBonus: score.speedBonus,
            totalScore: score.totalScore,
            responseTimeMs: score.elapsedMs,
            submittedAt: now,
          ),
          transaction: transaction,
        );

        await Participant.db.updateRow(
          session,
          participant.copyWith(score: participant.score + score.totalScore),
          transaction: transaction,
        );
      });
    } on DatabaseQueryException catch (e) {
      if (e.code == '23505') {
        throw StateError('You have already submitted an answer.');
      }
      rethrow;
    }
  }

  Future<QuestionReveal> getQuestionReveal(
    Session session, {
    required int roomId,
    required int questionId,
    required int participantId,
    required String sessionToken,
  }) async {
    final participant = await Participant.db.findById(
      session,
      participantId,
    );

    final room = await Room.db.findById(session, roomId);

    final validParticipantToken =
        participant != null && participant.sessionToken == sessionToken;
    final validHostToken =
        participant != null &&
        room != null &&
        participant.isHost &&
        room.hostParticipantId == participant.id &&
        room.hostToken == sessionToken;

    if (participant == null ||
        participant.roomId != roomId ||
        sessionToken.isEmpty ||
        (!validParticipantToken && !validHostToken)) {
      throw StateError('Participant authentication failed.');
    }

    final question = await Question.db.findById(session, questionId);

    if (question == null || question.roomId != roomId) {
      throw StateError('Question not found.');
    }

    final quiz = await Quiz.db.findById(session, question.quizId);
    if (quiz == null || quiz.roomId != roomId) {
      throw StateError('Quiz not found.');
    }

    final existingAnswer = await Answer.db.findFirstRow(
      session,
      where: (a) =>
          a.quizId.equals(question.quizId) &
          a.questionId.equals(questionId) &
          a.participantId.equals(participantId),
    );

    final progress = await ParticipantQuizProgress.db.findFirstRow(
      session,
      where: (p) =>
          p.quizId.equals(question.quizId) &
          p.participantId.equals(participantId),
    );

    final now = DateTime.now().toUtc();
    final isCurrentQuestionExpired =
        progress != null &&
        progress.currentQuestionId == questionId &&
        progress.questionEndsAt != null &&
        !now.isBefore(progress.questionEndsAt!.toUtc());

    final allowed = canRevealQuestion(
      questionEnded: question.endedAt != null,
      quizEnded: quiz.status == 'ended',
      hasSubmittedAnswer: existingAnswer != null,
      progressCompleted: progress?.isCompleted ?? false,
      progressPastQuestion:
          progress != null &&
          progress.currentQuestionIndex > question.orderIndex,
      isCurrentQuestionExpired: isCurrentQuestionExpired,
    );

    if (!allowed) {
      throw StateError(
        'Submit your answer or wait for the timer to expire before revealing the answer.',
      );
    }

    final correctIndex = question.correctOptionIndex;
    if (correctIndex == null) {
      throw StateError('Correct answer is unavailable.');
    }

    return QuestionReveal(
      questionId: question.id!,
      prompt: question.prompt,
      options: question.options,
      correctOptionIndex: correctIndex,
      explanation: question.explanation,
    );
  }

  Future<List<LeaderboardEntry>> getFinalLeaderboard(
    Session session, {
    required int roomId,
    required int quizId,
    required int participantId,
    required String sessionToken,
  }) async {
    final requester = await Participant.db.findById(
      session,
      participantId,
    );

    final room = await Room.db.findById(session, roomId);

    final validParticipantToken =
        requester != null && requester.sessionToken == sessionToken;
    final validHostToken =
        requester != null &&
        room != null &&
        requester.isHost &&
        room.hostParticipantId == requester.id &&
        room.hostToken == sessionToken;

    if (requester == null ||
        requester.roomId != roomId ||
        sessionToken.isEmpty ||
        (!validParticipantToken && !validHostToken)) {
      throw StateError('Participant authentication failed.');
    }

    final quiz = await Quiz.db.findById(session, quizId);

    if (quiz == null || quiz.roomId != roomId || quiz.status != 'ended') {
      throw StateError('Final leaderboard is available after the quiz ends.');
    }

    final participants = await Participant.db.find(
      session,
      where: (p) => p.roomId.equals(roomId),
    );

    final answers = await Answer.db.find(
      session,
      where: (a) => a.quizId.equals(quizId),
    );

    final entries = <LeaderboardEntry>[];

    for (final participant in participants) {
      final ownAnswers = answers
          .where((a) => a.participantId == participant.id)
          .toList();

      final correct = ownAnswers.where((a) => a.isCorrect).length;
      final incorrect = ownAnswers.length - correct;
      final totalResponse = ownAnswers.fold<int>(
        0,
        (sum, answer) => sum + answer.responseTimeMs,
      );
      final bonus = ownAnswers.fold<int>(
        0,
        (sum, answer) => sum + answer.speedBonus,
      );
      final quizScore = ownAnswers.fold<int>(
        0,
        (sum, answer) => sum + answer.totalScore,
      );

      entries.add(
        LeaderboardEntry(
          rank: 0,
          participantId: participant.id!,
          displayName: participant.displayName,
          score: quizScore,
          correctAnswers: correct,
          incorrectAnswers: incorrect,
          unanswered: (quiz.totalQuestions - ownAnswers.length).clamp(
            0,
            quiz.totalQuestions,
          ),
          accuracyPercent: quiz.totalQuestions == 0
              ? 0
              : correct * 100 / quiz.totalQuestions,
          averageResponseTimeMs: ownAnswers.isEmpty
              ? 0
              : totalResponse ~/ ownAnswers.length,
          totalResponseTimeMs: totalResponse,
          speedBonus: bonus,
        ),
      );
    }

    entries.sort((a, b) {
      final scoreOrder = b.score.compareTo(a.score);
      if (scoreOrder != 0) return scoreOrder;

      final correctOrder = b.correctAnswers.compareTo(a.correctAnswers);
      if (correctOrder != 0) return correctOrder;

      return a.totalResponseTimeMs.compareTo(b.totalResponseTimeMs);
    });

    var currentRank = 0;
    LeaderboardEntry? previous;

    for (var i = 0; i < entries.length; i++) {
      final entry = entries[i];

      final tied =
          previous != null &&
          previous.score == entry.score &&
          previous.correctAnswers == entry.correctAnswers &&
          previous.totalResponseTimeMs == entry.totalResponseTimeMs;

      if (!tied) currentRank = i + 1;

      entries[i] = LeaderboardEntry(
        rank: currentRank,
        participantId: entry.participantId,
        displayName: entry.displayName,
        score: entry.score,
        correctAnswers: entry.correctAnswers,
        incorrectAnswers: entry.incorrectAnswers,
        unanswered: entry.unanswered,
        accuracyPercent: entry.accuracyPercent,
        averageResponseTimeMs: entry.averageResponseTimeMs,
        totalResponseTimeMs: entry.totalResponseTimeMs,
        speedBonus: entry.speedBonus,
      );

      previous = entry;
    }

    return entries;
  }
}
