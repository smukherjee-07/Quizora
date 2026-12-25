import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../services/scoring_service.dart';

class AnswerEndpoint extends Endpoint {
  final ScoringService _scoringService = ScoringService();

  Future<void> submitAnswer(
    Session session,
    int roomId,
    int quizId,
    int questionId,
    int participantId,
    String sessionToken,
    int selectedOptionIndex,
  ) {
    return _scoringService.submitAnswer(
      session,
      roomId: roomId,
      quizId: quizId,
      questionId: questionId,
      participantId: participantId,
      sessionToken: sessionToken,
      selectedOptionIndex: selectedOptionIndex,
    );
  }

  Future<QuestionReveal> getQuestionReveal(
    Session session,
    int roomId,
    int questionId,
    int participantId,
    String sessionToken,
  ) {
    return _scoringService.getQuestionReveal(
      session,
      roomId: roomId,
      questionId: questionId,
      participantId: participantId,
      sessionToken: sessionToken,
    );
  }

  Future<List<LeaderboardEntry>> getFinalLeaderboard(
    Session session,
    int roomId,
    int quizId,
    int participantId,
    String sessionToken,
  ) {
    return _scoringService.getFinalLeaderboard(
      session,
      roomId: roomId,
      quizId: quizId,
      participantId: participantId,
      sessionToken: sessionToken,
    );
  }
}
