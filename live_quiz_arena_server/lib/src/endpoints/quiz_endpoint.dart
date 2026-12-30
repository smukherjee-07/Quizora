import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../services/quiz_service.dart';
import '../services/independent_progress_service.dart';

/// Serverpod endpoint for quiz genre selection, lifecycle, and question flow.
class QuizEndpoint extends Endpoint {
  final QuizService _quizService = QuizService();

  /// Returns all available quiz genres from the server question bank.
  Future<List<String>> getAvailableGenres(Session session) async {
    return _quizService.getAvailableGenres();
  }

  /// Selects (or updates) a preset or custom quiz genre (2-60 chars) and seeds
  /// a locked pending quiz for [roomId] (host only, strictly while the room
  /// status is `waiting`).
  ///
  /// Does not start the quiz or change `room.status`.
  Future<Quiz> selectGenre(
    Session session,
    int roomId,
    String hostToken,
    String genre, {
    int questionCount = QuizService.defaultQuestionCount,
    int timePerQuestionSeconds = QuizService.defaultTimePerQuestionSeconds,
    String difficulty = QuizService.defaultDifficulty,
    String? customContext,
  }) {
    if (hostToken.trim().isEmpty) {
      throw StateError('Only the room host can select a quiz genre.');
    }
    final cleanedGenre = genre.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (cleanedGenre.length < 2 || cleanedGenre.length > 60) {
      throw ArgumentError('Genre must be between 2 and 60 characters.');
    }
    return _quizService.selectGenre(
      session,
      roomId,
      hostToken,
      cleanedGenre,
      questionCount: questionCount,
      timePerQuestionSeconds: timePerQuestionSeconds,
      difficulty: difficulty,
      customContext: customContext,
    );
  }

  /// Starts the pending quiz for [roomId] (host only, strictly from `waiting`
  /// status with a saved genre), transitions the room and quiz to `inProgress`,
  /// and broadcasts `roomStarted`, `quizStarted`, and the first `questionShown`
  /// event.
  Future<Quiz> startQuiz(
    Session session,
    int roomId,
    String hostToken,
  ) {
    if (hostToken.trim().isEmpty) {
      throw StateError('Only the room host can start the quiz.');
    }
    return _quizService.startQuiz(session, roomId, hostToken);
  }

  /// Advances the active quiz to the next question, or ends it after the last
  /// question (host only).
  Future<Quiz> nextQuestion(
    Session session,
    int roomId,
    String hostToken,
  ) {
    return _quizService.nextQuestion(session, roomId, hostToken);
  }

  /// Ends the active or pending quiz for [roomId] (host only) and broadcasts
  /// `quizEnded`.
  Future<Quiz> endQuiz(
    Session session,
    int roomId,
    String hostToken,
  ) {
    return _quizService.endQuiz(session, roomId, hostToken);
  }

  /// Returns the active, pending, or most recent quiz state for [roomId].
  Future<Quiz?> getActiveQuiz(Session session, int roomId) {
    return _quizService.getActiveQuiz(session, roomId);
  }

  /// Returns the currently displayed question for [roomId]'s active quiz.
  ///
  /// Server-only fields (`correctOptionIndex`, `explanation`) are excluded by
  /// Serverpod serialization.
  Future<Question?> getCurrentQuestion(Session session, int roomId) {
    return _quizService.getCurrentQuestion(session, roomId);
  }

  Future<PlayerQuizState> getMyProgress(
    Session session,
    int roomId,
    int participantId,
    String sessionToken,
  ) {
    return IndependentProgressService().getMyProgress(
      session,
      roomId: roomId,
      participantId: participantId,
      sessionToken: sessionToken,
    );
  }

  Future<PlayerQuizState> advanceMyQuestion(
    Session session,
    int roomId,
    int participantId,
    String sessionToken,
  ) {
    return IndependentProgressService().advanceMyQuestion(
      session,
      roomId: roomId,
      participantId: participantId,
      sessionToken: sessionToken,
    );
  }
}
