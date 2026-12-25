import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:live_quiz_arena_client/live_quiz_arena_client.dart';

import '../core/serverpod_client.dart';

/// Immutable state for Person 2's quiz genre selection and question flow.
class QuizState {
  const QuizState({
    this.genres = const [],
    this.quiz,
    this.currentQuestion,
    this.selectedGenre,
    this.questionCount = 5,
    this.timePerQuestionSeconds = 20,
    this.remainingSeconds = 0,
    this.isLoadingGenres = false,
    this.isLoading = false,
    this.isActionInProgress = false,
    this.errorMessage,
    this.subscribedRoomId,
  });

  final List<String> genres;
  final Quiz? quiz;
  final Question? currentQuestion;
  final String? selectedGenre;
  final int questionCount;
  final int timePerQuestionSeconds;
  final int remainingSeconds;
  final bool isLoadingGenres;
  final bool isLoading;
  final bool isActionInProgress;
  final String? errorMessage;
  final int? subscribedRoomId;

  bool get isQuizPending => quiz?.status == 'pending';
  bool get isQuizInProgress => quiz?.status == 'inProgress';
  bool get isQuizEnded => quiz?.status == 'ended';
  bool get isTimeUp => isQuizInProgress && remainingSeconds <= 0;

  bool get isLastQuestion {
    final activeQuiz = quiz;
    if (activeQuiz == null) return false;
    return activeQuiz.currentQuestionIndex >= activeQuiz.totalQuestions - 1;
  }

  double get timerProgress {
    final total =
        currentQuestion?.timeLimitSeconds ?? quiz?.timePerQuestionSeconds ?? 0;
    if (total <= 0) return 0;
    return (remainingSeconds / total).clamp(0.0, 1.0);
  }

  QuizState copyWith({
    List<String>? genres,
    Quiz? quiz,
    Question? currentQuestion,
    String? selectedGenre,
    int? questionCount,
    int? timePerQuestionSeconds,
    int? remainingSeconds,
    bool? isLoadingGenres,
    bool? isLoading,
    bool? isActionInProgress,
    String? errorMessage,
    int? subscribedRoomId,
    bool clearError = false,
    bool clearQuestion = false,
    bool clearQuiz = false,
    bool clearSubscription = false,
  }) {
    return QuizState(
      genres: genres ?? this.genres,
      quiz: clearQuiz ? null : (quiz ?? this.quiz),
      currentQuestion: clearQuestion
          ? null
          : (currentQuestion ?? this.currentQuestion),
      selectedGenre: selectedGenre ?? this.selectedGenre,
      questionCount: questionCount ?? this.questionCount,
      timePerQuestionSeconds:
          timePerQuestionSeconds ?? this.timePerQuestionSeconds,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      isLoadingGenres: isLoadingGenres ?? this.isLoadingGenres,
      isLoading: isLoading ?? this.isLoading,
      isActionInProgress: isActionInProgress ?? this.isActionInProgress,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      subscribedRoomId: clearSubscription
          ? null
          : (subscribedRoomId ?? this.subscribedRoomId),
    );
  }
}

/// Manages genre loading, host quiz controls, real-time quiz events, and a
/// server-synced countdown timer derived from `quiz.questionEndsAt`.
class QuizNotifier extends StateNotifier<QuizState> {
  QuizNotifier() : super(const QuizState());

  static const String eventQuizStarted = 'quizStarted';
  static const String eventQuestionShown = 'questionShown';
  static const String eventQuizEnded = 'quizEnded';

  StreamSubscription<RoomEvent>? _roomSubscription;
  Timer? _countdownTimer;

  /// Loads available genres from the server question bank.
  Future<void> loadGenres() async {
    state = state.copyWith(isLoadingGenres: true, clearError: true);
    try {
      final genres = await client.quiz.getAvailableGenres();
      final nextSelected =
          state.selectedGenre ??
          state.quiz?.genre ??
          (genres.isNotEmpty ? genres.first : null);
      state = state.copyWith(
        genres: genres,
        selectedGenre: nextSelected,
        isLoadingGenres: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoadingGenres: false,
        errorMessage: 'Failed to load genres: $e',
      );
    }
  }

  /// Subscribes to P1's shared room stream (if needed) and recovers the
  /// authoritative quiz and question state from PostgreSQL.
  Future<void> syncQuizState(int roomId) async {
    _ensureSubscribed(roomId);
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final quiz = await client.quiz.getActiveQuiz(roomId);
      final question = (quiz != null && quiz.status == 'inProgress')
          ? await client.quiz.getCurrentQuestion(roomId)
          : null;

      state = state.copyWith(
        quiz: quiz,
        clearQuiz: quiz == null,
        currentQuestion: question,
        clearQuestion: question == null,
        selectedGenre: quiz?.genre ?? state.selectedGenre,
        questionCount: quiz?.totalQuestions ?? state.questionCount,
        timePerQuestionSeconds:
            quiz?.timePerQuestionSeconds ?? state.timePerQuestionSeconds,
        isLoading: false,
      );

      _syncCountdownTimer(quiz);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load quiz state: $e',
      );
    }
  }

  /// Updates the host's local genre selection before saving to the server.
  void setDraftGenre(String genre) {
    state = state.copyWith(selectedGenre: genre, clearError: true);
  }

  /// Updates the host's draft question count before saving to the server.
  void setDraftQuestionCount(int count) {
    state = state.copyWith(questionCount: count, clearError: true);
  }

  /// Updates the host's draft timer duration before saving to the server.
  void setDraftTimePerQuestion(int seconds) {
    state = state.copyWith(timePerQuestionSeconds: seconds, clearError: true);
  }

  /// Saves the selected genre and seeds quiz questions on the server (host).
  Future<bool> selectGenre({
    required int roomId,
    required String hostToken,
    required String genre,
    int? questionCount,
    int? timePerQuestionSeconds,
  }) async {
    if (hostToken.isEmpty) {
      state = state.copyWith(errorMessage: 'Only the host can select a genre.');
      return false;
    }

    state = state.copyWith(isActionInProgress: true, clearError: true);
    try {
      final quiz = await client.quiz.selectGenre(
        roomId,
        hostToken,
        genre,
        questionCount: questionCount ?? state.questionCount,
        timePerQuestionSeconds:
            timePerQuestionSeconds ?? state.timePerQuestionSeconds,
      );

      _ensureSubscribed(roomId);
      state = state.copyWith(
        quiz: quiz,
        clearQuestion: true,
        selectedGenre: quiz.genre,
        questionCount: quiz.totalQuestions,
        timePerQuestionSeconds: quiz.timePerQuestionSeconds,
        remainingSeconds: 0,
        isActionInProgress: false,
      );
      _stopCountdownTimer();
      return true;
    } catch (e) {
      state = state.copyWith(
        isActionInProgress: false,
        errorMessage: 'Failed to save genre: $e',
      );
      return false;
    }
  }

  /// Starts the pending quiz for [roomId] (host only).
  Future<bool> startQuiz({
    required int roomId,
    required String hostToken,
  }) async {
    if (hostToken.isEmpty) {
      state = state.copyWith(errorMessage: 'Only the host can start the quiz.');
      return false;
    }

    state = state.copyWith(isActionInProgress: true, clearError: true);
    try {
      final quiz = await client.quiz.startQuiz(roomId, hostToken);
      final question = await client.quiz.getCurrentQuestion(roomId);

      _ensureSubscribed(roomId);
      state = state.copyWith(
        quiz: quiz,
        currentQuestion: question,
        clearQuestion: question == null,
        isActionInProgress: false,
      );
      _syncCountdownTimer(quiz);
      return true;
    } catch (e) {
      state = state.copyWith(
        isActionInProgress: false,
        errorMessage: 'Failed to start quiz: $e',
      );
      return false;
    }
  }

  /// Advances to the next question or ends the quiz after the last one (host).
  Future<bool> nextQuestion({
    required int roomId,
    required String hostToken,
  }) async {
    if (hostToken.isEmpty) {
      state = state.copyWith(
        errorMessage: 'Only the host can advance questions.',
      );
      return false;
    }

    state = state.copyWith(isActionInProgress: true, clearError: true);
    try {
      final quiz = await client.quiz.nextQuestion(roomId, hostToken);
      final question = quiz.status == 'inProgress'
          ? await client.quiz.getCurrentQuestion(roomId)
          : null;

      state = state.copyWith(
        quiz: quiz,
        currentQuestion: question,
        clearQuestion: question == null,
        isActionInProgress: false,
      );
      _syncCountdownTimer(quiz);
      return true;
    } catch (e) {
      state = state.copyWith(
        isActionInProgress: false,
        errorMessage: 'Failed to advance question: $e',
      );
      return false;
    }
  }

  /// Ends the active or pending quiz (host only).
  Future<bool> endQuiz({
    required int roomId,
    required String hostToken,
  }) async {
    if (hostToken.isEmpty) {
      state = state.copyWith(errorMessage: 'Only the host can end the quiz.');
      return false;
    }

    state = state.copyWith(isActionInProgress: true, clearError: true);
    try {
      final quiz = await client.quiz.endQuiz(roomId, hostToken);
      state = state.copyWith(
        quiz: quiz,
        clearQuestion: true,
        remainingSeconds: 0,
        isActionInProgress: false,
      );
      _stopCountdownTimer();
      return true;
    } catch (e) {
      state = state.copyWith(
        isActionInProgress: false,
        errorMessage: 'Failed to end quiz: $e',
      );
      return false;
    }
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  /// Cancels active stream/timer subscriptions and clears quiz state.
  Future<void> reset() async {
    await _roomSubscription?.cancel();
    _roomSubscription = null;
    _stopCountdownTimer();
    state = const QuizState();
  }

  void _ensureSubscribed(int roomId) {
    if (state.subscribedRoomId == roomId && _roomSubscription != null) {
      return;
    }

    _roomSubscription?.cancel();
    state = state.copyWith(subscribedRoomId: roomId);
    _roomSubscription = client.room
        .watchRoom(roomId)
        .listen(
          (event) {
            if (event.eventType == eventQuizStarted ||
                event.eventType == eventQuestionShown ||
                event.eventType == eventQuizEnded) {
              _refreshFromEvent(roomId);
            }
          },
          onError: (Object error) {
            state = state.copyWith(errorMessage: 'Live sync error: $error');
          },
        );
  }

  Future<void> _refreshFromEvent(int roomId) async {
    try {
      final quiz = await client.quiz.getActiveQuiz(roomId);
      final question = (quiz != null && quiz.status == 'inProgress')
          ? await client.quiz.getCurrentQuestion(roomId)
          : null;

      if (!mounted) return;
      state = state.copyWith(
        quiz: quiz,
        clearQuiz: quiz == null,
        currentQuestion: question,
        clearQuestion: question == null,
        selectedGenre: quiz?.genre ?? state.selectedGenre,
      );
      _syncCountdownTimer(quiz);
    } catch (e) {
      if (!mounted) return;
      state = state.copyWith(errorMessage: 'Failed to sync quiz update: $e');
    }
  }

  void _syncCountdownTimer(Quiz? quiz) {
    _stopCountdownTimer();
    final endsAt = quiz?.questionEndsAt?.toUtc();
    if (quiz == null || quiz.status != 'inProgress' || endsAt == null) {
      state = state.copyWith(remainingSeconds: 0);
      return;
    }

    _updateRemainingSeconds(endsAt);
    _countdownTimer = Timer.periodic(const Duration(milliseconds: 250), (_) {
      if (!mounted) {
        _stopCountdownTimer();
        return;
      }
      _updateRemainingSeconds(endsAt);
    });
  }

  void _updateRemainingSeconds(DateTime endsAtUtc) {
    final diffMs = endsAtUtc.difference(DateTime.now().toUtc()).inMilliseconds;
    final seconds = diffMs <= 0 ? 0 : (diffMs / 1000).ceil();

    if (seconds != state.remainingSeconds) {
      state = state.copyWith(remainingSeconds: seconds);
    }
    if (seconds <= 0) {
      _stopCountdownTimer();
    }
  }

  void _stopCountdownTimer() {
    _countdownTimer?.cancel();
    _countdownTimer = null;
  }

  @override
  void dispose() {
    _roomSubscription?.cancel();
    _stopCountdownTimer();
    super.dispose();
  }
}

final quizProvider = StateNotifierProvider<QuizNotifier, QuizState>((ref) {
  return QuizNotifier();
});
