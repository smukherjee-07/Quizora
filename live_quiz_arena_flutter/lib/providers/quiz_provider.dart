import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:live_quiz_arena_client/live_quiz_arena_client.dart';

import '../core/serverpod_client.dart';

class QuizState {
  const QuizState({
    this.genres = const [],
    this.quiz,
    this.currentQuestion,
    this.playerProgress,
    this.selectedGenre,
    this.difficulty = 'medium',
    this.customContext = '',
    this.questionCount = 5,
    this.timePerQuestionSeconds = 20,
    this.remainingSeconds = 0,
    this.playerRemainingSeconds = 0,
    this.isLoadingGenres = false,
    this.isLoading = false,
    this.isActionInProgress = false,
    this.isSavingGenre = false,
    this.isStartingQuiz = false,
    this.isLoadingPlayerProgress = false,
    this.errorMessage,
    this.subscribedRoomId,
    this.lastGenreSavedAt,
    this.lastStreamSyncTick = 0,
  });

  final List<String> genres;
  final Quiz? quiz;

  // Legacy shared question. Kept for compatibility with existing screens.
  final Question? currentQuestion;

  // Each participant has their own question and timer.
  final PlayerQuizState? playerProgress;

  final String? selectedGenre;
  final String difficulty;
  final String customContext;
  final int questionCount;
  final int timePerQuestionSeconds;
  final int remainingSeconds;
  final int playerRemainingSeconds;
  final bool isLoadingGenres;
  final bool isLoading;
  final bool isActionInProgress;
  final bool isSavingGenre;
  final bool isStartingQuiz;
  final bool isLoadingPlayerProgress;
  final String? errorMessage;
  final int? subscribedRoomId;
  final DateTime? lastGenreSavedAt;
  final int lastStreamSyncTick;

  bool get isQuizPending => quiz?.status == 'pending';
  bool get isQuizInProgress => quiz?.status == 'inProgress';
  bool get isQuizEnded => quiz?.status == 'ended';
  bool get isTimeUp => isQuizInProgress && remainingSeconds <= 0;
  bool get isPlayerTimeUp => isQuizInProgress && playerRemainingSeconds <= 0;

  bool get isPlayerCompleted => playerProgress?.isCompleted ?? false;

  bool get isLastPlayerQuestion {
    final progress = playerProgress;
    if (progress == null) return false;
    return progress.currentQuestionIndex >= progress.totalQuestions - 1;
  }

  double get playerTimerProgress {
    final total = playerProgress?.question?.timeLimitSeconds ?? 0;
    if (total <= 0) return 0;
    return (playerRemainingSeconds / total).clamp(0.0, 1.0);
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
    PlayerQuizState? playerProgress,
    String? selectedGenre,
    String? difficulty,
    String? customContext,
    int? questionCount,
    int? timePerQuestionSeconds,
    int? remainingSeconds,
    int? playerRemainingSeconds,
    bool? isLoadingGenres,
    bool? isLoading,
    bool? isActionInProgress,
    bool? isSavingGenre,
    bool? isStartingQuiz,
    bool? isLoadingPlayerProgress,
    String? errorMessage,
    int? subscribedRoomId,
    DateTime? lastGenreSavedAt,
    int? lastStreamSyncTick,
    bool clearError = false,
    bool clearQuestion = false,
    bool clearQuiz = false,
    bool clearPlayerProgress = false,
    bool clearSubscription = false,
    bool clearGenreSaved = false,
  }) {
    return QuizState(
      genres: genres ?? this.genres,
      quiz: clearQuiz ? null : (quiz ?? this.quiz),
      currentQuestion: clearQuestion
          ? null
          : (currentQuestion ?? this.currentQuestion),
      playerProgress: clearPlayerProgress
          ? null
          : (playerProgress ?? this.playerProgress),
      selectedGenre: selectedGenre ?? this.selectedGenre,
      difficulty: difficulty ?? this.difficulty,
      customContext: customContext ?? this.customContext,
      questionCount: questionCount ?? this.questionCount,
      timePerQuestionSeconds:
          timePerQuestionSeconds ?? this.timePerQuestionSeconds,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      playerRemainingSeconds:
          playerRemainingSeconds ?? this.playerRemainingSeconds,
      isLoadingGenres: isLoadingGenres ?? this.isLoadingGenres,
      isLoading: isLoading ?? this.isLoading,
      isActionInProgress: isActionInProgress ?? this.isActionInProgress,
      isSavingGenre: isSavingGenre ?? this.isSavingGenre,
      isStartingQuiz: isStartingQuiz ?? this.isStartingQuiz,
      isLoadingPlayerProgress:
          isLoadingPlayerProgress ?? this.isLoadingPlayerProgress,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      subscribedRoomId: clearSubscription
          ? null
          : (subscribedRoomId ?? this.subscribedRoomId),
      lastGenreSavedAt: clearGenreSaved
          ? null
          : (lastGenreSavedAt ?? this.lastGenreSavedAt),
      lastStreamSyncTick: lastStreamSyncTick ?? this.lastStreamSyncTick,
    );
  }
}

class QuizNotifier extends StateNotifier<QuizState> {
  QuizNotifier() : super(const QuizState());

  static const String eventQuizStarted = 'quizStarted';
  static const String eventQuestionShown = 'questionShown';
  static const String eventQuizEnded = 'quizEnded';

  StreamSubscription<RoomEvent>? _roomSubscription;
  Timer? _countdownTimer;
  Timer? _playerCountdownTimer;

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

  Future<void> syncQuizState(int roomId) async {
    _ensureSubscribed(roomId);
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final quiz = await client.quiz.getActiveQuiz(roomId);
      final question = quiz != null && quiz.status == 'inProgress'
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

      if (quiz == null || quiz.status != 'inProgress') {
        _stopPlayerCountdownTimer();
        state = state.copyWith(clearPlayerProgress: true);
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load quiz state: $e',
      );
    }
  }

  Future<void> syncPlayerProgress({
    required int roomId,
    required int participantId,
    required String sessionToken,
  }) async {
    if (sessionToken.isEmpty) {
      state = state.copyWith(
        errorMessage: 'Participant session is unavailable. Rejoin the room.',
      );
      return;
    }

    if (state.quiz?.status != 'inProgress') return;

    state = state.copyWith(
      isLoadingPlayerProgress: true,
      clearError: true,
    );

    try {
      final progress = await client.quiz.getMyProgress(
        roomId,
        participantId,
        sessionToken,
      );

      if (!mounted) return;

      state = state.copyWith(
        playerProgress: progress,
        playerRemainingSeconds: 0,
        isLoadingPlayerProgress: false,
      );

      _syncPlayerCountdown(progress);
    } catch (e) {
      if (!mounted) return;

      state = state.copyWith(
        isLoadingPlayerProgress: false,
        errorMessage: 'Failed to load your question: $e',
      );
    }
  }

  Future<bool> advanceMyQuestion({
    required int roomId,
    required int participantId,
    required String sessionToken,
  }) async {
    if (sessionToken.isEmpty) {
      state = state.copyWith(
        errorMessage: 'Participant session is unavailable. Rejoin the room.',
      );
      return false;
    }

    state = state.copyWith(isActionInProgress: true, clearError: true);

    try {
      final progress = await client.quiz.advanceMyQuestion(
        roomId,
        participantId,
        sessionToken,
      );

      if (!mounted) return false;

      state = state.copyWith(
        playerProgress: progress,
        isActionInProgress: false,
      );

      _syncPlayerCountdown(progress);
      return true;
    } catch (e) {
      if (!mounted) return false;

      state = state.copyWith(
        isActionInProgress: false,
        errorMessage: 'Could not advance your question: $e',
      );
      return false;
    }
  }

  void setDraftGenre(String genre) {
    state = state.copyWith(selectedGenre: genre, clearError: true);
  }

  void setDraftDifficulty(String difficulty) {
    state = state.copyWith(difficulty: difficulty, clearError: true);
  }

  void setDraftCustomContext(String customContext) {
    state = state.copyWith(customContext: customContext, clearError: true);
  }

  void setDraftQuestionCount(int count) {
    state = state.copyWith(questionCount: count, clearError: true);
  }

  void setDraftTimePerQuestion(int seconds) {
    state = state.copyWith(
      timePerQuestionSeconds: seconds,
      clearError: true,
    );
  }

  Future<bool> selectGenre({
    required int roomId,
    required String hostToken,
    required String genre,
    int? questionCount,
    int? timePerQuestionSeconds,
    String? difficulty,
    String? customContext,
  }) async {
    if (hostToken.isEmpty) {
      state = state.copyWith(errorMessage: 'Only the host can select a genre.');
      return false;
    }

    final cleanedGenre = genre.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (cleanedGenre.length < 2 || cleanedGenre.length > 60) {
      state = state.copyWith(
        errorMessage: 'Enter a genre or topic between 2 and 60 characters.',
      );
      return false;
    }

    final rawContext = (customContext ?? state.customContext).trim();
    final safeContext = rawContext.isEmpty ? null : rawContext;
    final resolvedDifficulty = difficulty ?? state.difficulty;

    state = state.copyWith(
      isActionInProgress: true,
      isSavingGenre: true,
      clearError: true,
    );

    try {
      final quiz = await client.quiz.selectGenre(
        roomId,
        hostToken,
        cleanedGenre,
        questionCount: questionCount ?? state.questionCount,
        timePerQuestionSeconds:
            timePerQuestionSeconds ?? state.timePerQuestionSeconds,
        difficulty: resolvedDifficulty,
        customContext: safeContext,
      );

      _ensureSubscribed(roomId);

      state = state.copyWith(
        quiz: quiz,
        clearQuestion: true,
        clearPlayerProgress: true,
        selectedGenre: quiz.genre,
        difficulty: resolvedDifficulty,
        customContext: rawContext,
        questionCount: quiz.totalQuestions,
        timePerQuestionSeconds: quiz.timePerQuestionSeconds,
        remainingSeconds: 0,
        playerRemainingSeconds: 0,
        isActionInProgress: false,
        isSavingGenre: false,
        lastGenreSavedAt: DateTime.now(),
      );

      _stopCountdownTimer();
      _stopPlayerCountdownTimer();
      return true;
    } catch (e) {
      final raw = e.toString();
      final isCustomGenre = !state.genres.any(
        (g) => g.toLowerCase() == cleanedGenre.toLowerCase(),
      );
      final isServerGenerationError =
          raw.contains("Couldn't generate questions") ||
          (isCustomGenre &&
              (raw.contains('Internal Server Error') ||
                  raw.contains('statusCode = 500')));
      final friendly = isServerGenerationError
          ? "Couldn't generate questions, please try again"
          : 'Failed to save genre: $e';
      state = state.copyWith(
        isActionInProgress: false,
        isSavingGenre: false,
        errorMessage: friendly,
      );
      return false;
    }
  }

  Future<bool> startQuiz({
    required int roomId,
    required String hostToken,
  }) async {
    if (hostToken.isEmpty) {
      state = state.copyWith(errorMessage: 'Only the host can start the quiz.');
      return false;
    }

    state = state.copyWith(
      isActionInProgress: true,
      isStartingQuiz: true,
      clearError: true,
    );

    try {
      final quiz = await client.quiz.startQuiz(roomId, hostToken);
      final question = await client.quiz.getCurrentQuestion(roomId);

      _ensureSubscribed(roomId);

      state = state.copyWith(
        quiz: quiz,
        currentQuestion: question,
        clearQuestion: question == null,
        clearPlayerProgress: true,
        isActionInProgress: false,
        isStartingQuiz: false,
      );

      _syncCountdownTimer(quiz);
      return true;
    } catch (e) {
      state = state.copyWith(
        isActionInProgress: false,
        isStartingQuiz: false,
        errorMessage: 'Failed to start quiz: $e',
      );
      return false;
    }
  }

  // Legacy shared progression is intentionally not used by the question screen.
  Future<bool> nextQuestion({
    required int roomId,
    required String hostToken,
  }) async {
    state = state.copyWith(
      errorMessage: 'Questions now advance independently for each participant.',
    );
    return false;
  }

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
        clearPlayerProgress: true,
        remainingSeconds: 0,
        playerRemainingSeconds: 0,
        isActionInProgress: false,
      );

      _stopCountdownTimer();
      _stopPlayerCountdownTimer();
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

  Future<void> reset() async {
    await _roomSubscription?.cancel();
    _roomSubscription = null;
    _stopCountdownTimer();
    _stopPlayerCountdownTimer();
    state = const QuizState();
  }

  void clearGenreSavedFlag() {
    state = state.copyWith(clearGenreSaved: true);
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
            if (event.eventType == eventQuizEnded) {
              _refreshFromEvent(roomId, isQuizEnded: true);
            } else if (event.eventType == eventQuizStarted ||
                event.eventType == eventQuestionShown ||
                event.eventType == 'leaderboardUpdated' ||
                event.eventType == 'answerSubmitted' ||
                event.eventType == 'scoreUpdated') {
              _refreshFromEvent(roomId);
            }
          },
          onError: (Object error) {
            state = state.copyWith(errorMessage: 'Live sync error: $error');
          },
        );
  }

  Future<void> _refreshFromEvent(int roomId, {bool isQuizEnded = false}) async {
    try {
      final quiz = await client.quiz.getActiveQuiz(roomId);
      final question = quiz != null && quiz.status == 'inProgress'
          ? await client.quiz.getCurrentQuestion(roomId)
          : null;

      if (!mounted) return;

      state = state.copyWith(
        quiz: quiz,
        clearQuiz: quiz == null,
        currentQuestion: question,
        clearQuestion: question == null,
        selectedGenre: quiz?.genre ?? state.selectedGenre,
        lastStreamSyncTick: state.lastStreamSyncTick + 1,
      );

      _syncCountdownTimer(quiz);

      if (isQuizEnded || quiz == null || quiz.status != 'inProgress') {
        _stopPlayerCountdownTimer();
        state = state.copyWith(clearPlayerProgress: true);
      }
      if (isQuizEnded || quiz?.status == 'ended') {
        await _roomSubscription?.cancel();
        _roomSubscription = null;
        if (mounted) {
          state = state.copyWith(clearSubscription: true);
        }
      }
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

    _countdownTimer = Timer.periodic(
      const Duration(milliseconds: 250),
      (_) {
        if (!mounted) {
          _stopCountdownTimer();
          return;
        }
        _updateRemainingSeconds(endsAt);
      },
    );
  }

  void _syncPlayerCountdown(PlayerQuizState progress) {
    _stopPlayerCountdownTimer();

    final endsAt = progress.questionEndsAt?.toUtc();

    if (progress.isCompleted || progress.question == null || endsAt == null) {
      state = state.copyWith(playerRemainingSeconds: 0);
      return;
    }

    _updatePlayerRemainingSeconds(endsAt);

    _playerCountdownTimer = Timer.periodic(
      const Duration(milliseconds: 250),
      (_) {
        if (!mounted) {
          _stopPlayerCountdownTimer();
          return;
        }
        _updatePlayerRemainingSeconds(endsAt);
      },
    );
  }

  void _updateRemainingSeconds(DateTime endsAtUtc) {
    final diffMs = endsAtUtc.difference(DateTime.now().toUtc()).inMilliseconds;
    final seconds = diffMs <= 0 ? 0 : (diffMs / 1000).ceil();

    if (seconds != state.remainingSeconds) {
      state = state.copyWith(remainingSeconds: seconds);
    }

    if (seconds <= 0) _stopCountdownTimer();
  }

  void _updatePlayerRemainingSeconds(DateTime endsAtUtc) {
    final diffMs = endsAtUtc.difference(DateTime.now().toUtc()).inMilliseconds;
    final seconds = diffMs <= 0 ? 0 : (diffMs / 1000).ceil();

    if (seconds != state.playerRemainingSeconds) {
      state = state.copyWith(playerRemainingSeconds: seconds);
    }

    if (seconds <= 0) _stopPlayerCountdownTimer();
  }

  void _stopCountdownTimer() {
    _countdownTimer?.cancel();
    _countdownTimer = null;
  }

  void _stopPlayerCountdownTimer() {
    _playerCountdownTimer?.cancel();
    _playerCountdownTimer = null;
  }

  @override
  void dispose() {
    _roomSubscription?.cancel();
    _stopCountdownTimer();
    _stopPlayerCountdownTimer();
    super.dispose();
  }
}

final quizProvider = StateNotifierProvider<QuizNotifier, QuizState>((ref) {
  return QuizNotifier();
});
