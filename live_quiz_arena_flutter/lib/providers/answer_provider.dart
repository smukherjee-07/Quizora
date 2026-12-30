import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:live_quiz_arena_client/live_quiz_arena_client.dart';

import '../core/serverpod_client.dart';

class AnswerState {
  const AnswerState({
    this.isSubmitting = false,
    this.isLoading = false,
    this.submittedQuestionIds = const {},
    this.reveal,
    this.leaderboard = const [],
    this.errorMessage,
  });

  final bool isSubmitting;
  final bool isLoading;
  final Set<int> submittedQuestionIds;
  final QuestionReveal? reveal;
  final List<LeaderboardEntry> leaderboard;
  final String? errorMessage;

  bool hasSubmitted(int questionId) =>
      submittedQuestionIds.contains(questionId);

  AnswerState copyWith({
    bool? isSubmitting,
    bool? isLoading,
    Set<int>? submittedQuestionIds,
    QuestionReveal? reveal,
    List<LeaderboardEntry>? leaderboard,
    String? errorMessage,
    bool clearReveal = false,
    bool clearError = false,
  }) {
    return AnswerState(
      isSubmitting: isSubmitting ?? this.isSubmitting,
      isLoading: isLoading ?? this.isLoading,
      submittedQuestionIds: submittedQuestionIds ?? this.submittedQuestionIds,
      reveal: clearReveal ? null : (reveal ?? this.reveal),
      leaderboard: leaderboard ?? this.leaderboard,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class AnswerNotifier extends StateNotifier<AnswerState> {
  AnswerNotifier() : super(const AnswerState());

  Future<bool> submitAnswer({
    required int roomId,
    required int quizId,
    required int questionId,
    required int participantId,
    required String sessionToken,
    required int selectedOptionIndex,
  }) async {
    if (sessionToken.isEmpty) {
      state = state.copyWith(
        errorMessage:
            'Your participant session is unavailable. Rejoin the room.',
      );
      return false;
    }

    if (state.hasSubmitted(questionId)) {
      return false;
    }

    state = state.copyWith(isSubmitting: true, clearError: true);

    try {
      await client.answer.submitAnswer(
        roomId,
        quizId,
        questionId,
        participantId,
        sessionToken,
        selectedOptionIndex,
      );

      state = state.copyWith(
        isSubmitting: false,
        submittedQuestionIds: {
          ...state.submittedQuestionIds,
          questionId,
        },
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: 'Answer submission failed: $e',
      );
      return false;
    }
  }

  Future<void> loadReveal({
    required int roomId,
    required int questionId,
    required int participantId,
    required String sessionToken,
  }) async {
    if (sessionToken.isEmpty) return;

    try {
      final result = await client.answer.getQuestionReveal(
        roomId,
        questionId,
        participantId,
        sessionToken,
      );

      state = state.copyWith(reveal: result, clearError: true);
    } catch (e) {
      state = state.copyWith(
        errorMessage: 'Could not load answer reveal: $e',
      );
    }
  }

  Future<void> loadLeaderboard({
    required int roomId,
    required int quizId,
    required int participantId,
    required String sessionToken,
  }) async {
    if (sessionToken.isEmpty) return;

    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final result = await client.answer.getFinalLeaderboard(
        roomId,
        quizId,
        participantId,
        sessionToken,
      );

      state = state.copyWith(
        isLoading: false,
        leaderboard: result,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Could not load leaderboard: $e',
      );
    }
  }

  void clearReveal() {
    state = state.copyWith(clearReveal: true);
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  void reset() {
    state = const AnswerState();
  }
}

final answerProvider = StateNotifierProvider<AnswerNotifier, AnswerState>((
  ref,
) {
  return AnswerNotifier();
});
