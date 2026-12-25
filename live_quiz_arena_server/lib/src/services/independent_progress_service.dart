import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

class IndependentProgressService {
  Future<Participant> _authorize(
    Session session,
    int roomId,
    int participantId,
    String token, {
    Transaction? transaction,
  }) async {
    final participant = await Participant.db.findById(
      session,
      participantId,
      transaction: transaction,
    );
    if (participant == null || participant.roomId != roomId) {
      throw StateError('Participant not found in this room.');
    }

    final room = await Room.db.findById(
      session,
      roomId,
      transaction: transaction,
    );
    if (room == null) {
      throw StateError('Room not found.');
    }

    final participantAuth =
        token.isNotEmpty && participant.sessionToken == token;
    final hostAuth =
        participant.isHost &&
        token.isNotEmpty &&
        room.hostToken == token &&
        room.hostParticipantId == participant.id;

    if (!participantAuth && !hostAuth) {
      throw StateError('Invalid participant session.');
    }

    return participant;
  }

  Future<Quiz> _activeQuiz(
    Session session,
    int roomId, {
    Transaction? transaction,
  }) async {
    final quiz = await Quiz.db.findFirstRow(
      session,
      where: (q) => q.roomId.equals(roomId) & q.status.equals('inProgress'),
      transaction: transaction,
    );
    if (quiz == null) {
      throw StateError('No quiz is currently in progress.');
    }
    return quiz;
  }

  /// Atomically retrieves or creates the participant's progress row using
  /// `ON CONFLICT DO NOTHING` (`ignoreConflicts: true`), so concurrent
  /// requests converge cleanly on the single unique row.
  Future<ParticipantQuizProgress> _getOrCreateProgress(
    Session session,
    Quiz quiz,
    int roomId,
    int participantId, {
    Transaction? transaction,
    bool lockForUpdate = false,
  }) async {
    var progress = await ParticipantQuizProgress.db.findFirstRow(
      session,
      where: (p) =>
          p.quizId.equals(quiz.id!) & p.participantId.equals(participantId),
      transaction: transaction,
      lockMode: lockForUpdate ? LockMode.forUpdate : null,
    );

    if (progress != null) return progress;

    final firstQuestion = await Question.db.findFirstRow(
      session,
      where: (q) => q.quizId.equals(quiz.id!) & q.orderIndex.equals(0),
      transaction: transaction,
    );

    if (firstQuestion == null) {
      throw StateError('The quiz has no questions.');
    }

    final now = DateTime.now().toUtc();

    await ParticipantQuizProgress.db.insert(
      session,
      [
        ParticipantQuizProgress(
          quizId: quiz.id!,
          roomId: roomId,
          participantId: participantId,
          currentQuestionIndex: 0,
          currentQuestionId: firstQuestion.id,
          questionStartedAt: now,
          questionEndsAt: now.add(
            Duration(seconds: firstQuestion.timeLimitSeconds),
          ),
          isCompleted: false,
          completedAt: null,
        ),
      ],
      ignoreConflicts: true,
      transaction: transaction,
    );

    progress = await ParticipantQuizProgress.db.findFirstRow(
      session,
      where: (p) =>
          p.quizId.equals(quiz.id!) & p.participantId.equals(participantId),
      transaction: transaction,
      lockMode: lockForUpdate ? LockMode.forUpdate : null,
    );

    if (progress == null) {
      throw StateError('Failed to initialize player quiz progress.');
    }

    return progress;
  }

  Future<PlayerQuizState> _buildPlayerQuizState(
    Session session, {
    required Quiz quiz,
    required Participant participant,
    required ParticipantQuizProgress progress,
    Transaction? transaction,
  }) async {
    Question? question;
    Answer? answer;

    if (progress.currentQuestionId != null) {
      question = await Question.db.findById(
        session,
        progress.currentQuestionId!,
        transaction: transaction,
      );

      answer = await Answer.db.findFirstRow(
        session,
        where: (a) =>
            a.quizId.equals(quiz.id!) &
            a.questionId.equals(progress.currentQuestionId!) &
            a.participantId.equals(participant.id!),
        transaction: transaction,
      );
    }

    return PlayerQuizState(
      quizId: quiz.id!,
      totalQuestions: quiz.totalQuestions,
      currentQuestionIndex: progress.currentQuestionIndex,
      question: question,
      questionStartedAt: progress.questionStartedAt,
      questionEndsAt: progress.questionEndsAt,
      isCompleted: progress.isCompleted,
      totalScore: participant.score,
      selectedOptionIndex: answer?.selectedOptionIndex,
      earnedPoints: answer?.totalScore,
    );
  }

  Future<PlayerQuizState> getMyProgress(
    Session session, {
    required int roomId,
    required int participantId,
    required String sessionToken,
  }) {
    return session.db.transaction((transaction) async {
      final participant = await _authorize(
        session,
        roomId,
        participantId,
        sessionToken,
        transaction: transaction,
      );

      final quiz = await _activeQuiz(
        session,
        roomId,
        transaction: transaction,
      );

      final progress = await _getOrCreateProgress(
        session,
        quiz,
        roomId,
        participantId,
        transaction: transaction,
      );

      return _buildPlayerQuizState(
        session,
        quiz: quiz,
        participant: participant,
        progress: progress,
        transaction: transaction,
      );
    });
  }

  Future<PlayerQuizState> advanceMyQuestion(
    Session session, {
    required int roomId,
    required int participantId,
    required String sessionToken,
  }) {
    return session.db.transaction((transaction) async {
      final participant = await _authorize(
        session,
        roomId,
        participantId,
        sessionToken,
        transaction: transaction,
      );

      final quiz = await _activeQuiz(
        session,
        roomId,
        transaction: transaction,
      );

      // Lock this participant's progress row so simultaneous advance requests
      // are serialized and cannot skip questions or corrupt completion state.
      final progress = await _getOrCreateProgress(
        session,
        quiz,
        roomId,
        participantId,
        transaction: transaction,
        lockForUpdate: true,
      );

      if (progress.isCompleted || progress.currentQuestionId == null) {
        throw StateError('You have completed this quiz.');
      }

      final currentQuestionId = progress.currentQuestionId!;

      final answer = await Answer.db.findFirstRow(
        session,
        where: (a) =>
            a.quizId.equals(quiz.id!) &
            a.questionId.equals(currentQuestionId) &
            a.participantId.equals(participantId),
        transaction: transaction,
      );

      final now = DateTime.now().toUtc();
      final deadline = progress.questionEndsAt;

      if (answer == null &&
          deadline != null &&
          now.isBefore(deadline.toUtc())) {
        throw StateError(
          'Submit your answer or wait for the question timer to expire.',
        );
      }

      final nextIndex = progress.currentQuestionIndex + 1;
      final ParticipantQuizProgress updatedProgress;

      if (nextIndex >= quiz.totalQuestions) {
        updatedProgress = await ParticipantQuizProgress.db.updateRow(
          session,
          progress.copyWith(
            currentQuestionId: null,
            questionStartedAt: null,
            questionEndsAt: null,
            isCompleted: true,
            completedAt: now,
          ),
          transaction: transaction,
        );
      } else {
        final nextQuestion = await Question.db.findFirstRow(
          session,
          where: (q) =>
              q.quizId.equals(quiz.id!) & q.orderIndex.equals(nextIndex),
          transaction: transaction,
        );

        if (nextQuestion == null) {
          throw StateError('Next question was not found.');
        }

        updatedProgress = await ParticipantQuizProgress.db.updateRow(
          session,
          progress.copyWith(
            currentQuestionIndex: nextIndex,
            currentQuestionId: nextQuestion.id,
            questionStartedAt: now,
            questionEndsAt: now.add(
              Duration(seconds: nextQuestion.timeLimitSeconds),
            ),
            isCompleted: false,
            completedAt: null,
          ),
          transaction: transaction,
        );
      }

      return _buildPlayerQuizState(
        session,
        quiz: quiz,
        participant: participant,
        progress: updatedProgress,
        transaction: transaction,
      );
    });
  }
}
