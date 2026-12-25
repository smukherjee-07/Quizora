import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

class IndependentProgressService {
  Future<Participant> _authorize(
    Session session,
    int roomId,
    int participantId,
    String token,
  ) async {
    final participant = await Participant.db.findById(session, participantId);
    if (participant == null || participant.roomId != roomId) {
      throw StateError('Participant not found in this room.');
    }

    final room = await Room.db.findById(session, roomId);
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

  Future<Quiz> _activeQuiz(Session session, int roomId) async {
    final quiz = await Quiz.db.findFirstRow(
      session,
      where: (q) => q.roomId.equals(roomId) & q.status.equals('inProgress'),
    );
    if (quiz == null) {
      throw StateError('No quiz is currently in progress.');
    }
    return quiz;
  }

  Future<ParticipantQuizProgress> _getOrCreateProgress(
    Session session,
    Quiz quiz,
    int roomId,
    int participantId,
  ) async {
    var progress = await ParticipantQuizProgress.db.findFirstRow(
      session,
      where: (p) =>
          p.quizId.equals(quiz.id!) & p.participantId.equals(participantId),
    );

    if (progress != null) return progress;

    final firstQuestion = await Question.db.findFirstRow(
      session,
      where: (q) => q.quizId.equals(quiz.id!) & q.orderIndex.equals(0),
    );

    if (firstQuestion == null) {
      throw StateError('The quiz has no questions.');
    }

    final now = DateTime.now().toUtc();

    progress = await ParticipantQuizProgress.db.insertRow(
      session,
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
    );

    return progress;
  }

  Future<PlayerQuizState> getMyProgress(
    Session session, {
    required int roomId,
    required int participantId,
    required String sessionToken,
  }) async {
    final participant = await _authorize(
      session,
      roomId,
      participantId,
      sessionToken,
    );

    final quiz = await _activeQuiz(session, roomId);

    final progress = await _getOrCreateProgress(
      session,
      quiz,
      roomId,
      participantId,
    );

    Question? question;
    Answer? answer;

    if (progress.currentQuestionId != null) {
      question = await Question.db.findById(
        session,
        progress.currentQuestionId!,
      );

      answer = await Answer.db.findFirstRow(
        session,
        where: (a) =>
            a.quizId.equals(quiz.id!) &
            a.questionId.equals(progress.currentQuestionId!) &
            a.participantId.equals(participantId),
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

  Future<PlayerQuizState> advanceMyQuestion(
    Session session, {
    required int roomId,
    required int participantId,
    required String sessionToken,
  }) async {
    await _authorize(session, roomId, participantId, sessionToken);

    final quiz = await _activeQuiz(session, roomId);

    final progress = await _getOrCreateProgress(
      session,
      quiz,
      roomId,
      participantId,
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
    );

    final now = DateTime.now().toUtc();
    final deadline = progress.questionEndsAt;

    if (answer == null && deadline != null && now.isBefore(deadline)) {
      throw StateError(
        'Submit your answer or wait for the question timer to expire.',
      );
    }

    final nextIndex = progress.currentQuestionIndex + 1;

    if (nextIndex >= quiz.totalQuestions) {
      await ParticipantQuizProgress.db.updateRow(
        session,
        progress.copyWith(
          currentQuestionId: null,
          questionStartedAt: null,
          questionEndsAt: null,
          isCompleted: true,
          completedAt: now,
        ),
      );
    } else {
      final nextQuestion = await Question.db.findFirstRow(
        session,
        where: (q) =>
            q.quizId.equals(quiz.id!) & q.orderIndex.equals(nextIndex),
      );

      if (nextQuestion == null) {
        throw StateError('Next question was not found.');
      }

      await ParticipantQuizProgress.db.updateRow(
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
      );
    }

    return getMyProgress(
      session,
      roomId: roomId,
      participantId: participantId,
      sessionToken: sessionToken,
    );
  }
}
