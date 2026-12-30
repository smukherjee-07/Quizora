import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:live_quiz_arena_client/live_quiz_arena_client.dart';

import '../../core/app_router.dart';
import '../../core/app_theme.dart';
import '../../core/quizora_widgets.dart';
import '../../providers/answer_provider.dart';
import '../../providers/quiz_provider.dart';
import '../../providers/room_provider.dart';

class QuestionScreen extends ConsumerStatefulWidget {
  const QuestionScreen({
    super.key,
    required this.roomCode,
    this.onQuizEnded,
    this.onBackToHome,
  });

  final String roomCode;
  final VoidCallback? onQuizEnded;
  final VoidCallback? onBackToHome;

  @override
  ConsumerState<QuestionScreen> createState() => _QuestionScreenState();
}

class _QuestionScreenState extends ConsumerState<QuestionScreen> {
  static const _optionLabels = ['A', 'B', 'C', 'D'];

  int? _selectedOption;
  int? _hoveredOption;
  bool _leaderboardLoadInFlight = false;
  bool _endCallbackCalled = false;
  bool _progressSyncInFlight = false;
  bool _isReturningHome = false;
  Timer? _standingsPollTimer;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;

      final roomId = ref.read(roomProvider).room?.id;
      if (roomId != null) {
        await _syncAll(roomId);
      }
      _startStandingsPolling();
    });
  }

  @override
  void dispose() {
    _standingsPollTimer?.cancel();
    super.dispose();
  }

  void _startStandingsPolling() {
    _standingsPollTimer?.cancel();
    _standingsPollTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!mounted) {
        _standingsPollTimer?.cancel();
        return;
      }
      final quiz = ref.read(quizProvider).quiz;
      if (quiz?.status == 'inProgress') {
        ref.read(roomProvider.notifier).refreshParticipants();
      } else if (quiz?.status == 'ended') {
        _standingsPollTimer?.cancel();
      }
    });
  }

  Future<void> _refreshLiveLeaderboard(int roomId) async {
    await ref.read(roomProvider.notifier).refreshParticipants();
  }

  Future<void> _syncAll(int roomId) async {
    await ref.read(quizProvider.notifier).syncQuizState(roomId);
    if (!mounted) return;

    await _refreshLiveLeaderboard(roomId);
    if (!mounted) return;

    final quiz = ref.read(quizProvider).quiz;
    if (quiz?.status == 'ended' && quiz?.id != null) {
      _standingsPollTimer?.cancel();
      await ref.read(roomProvider.notifier).closeStreamAndClearStorage();
      if (!mounted) return;
      await _loadLeaderboard(roomId, quiz!.id!);
      return;
    }

    await _syncPlayerProgress(roomId);
  }

  Future<void> _syncPlayerProgress(int roomId) async {
    if (_progressSyncInFlight) return;

    final room = ref.read(roomProvider);
    final participantId = room.currentParticipant?.id;
    final token = _sessionToken();

    if (participantId == null || token.isEmpty) return;

    _progressSyncInFlight = true;
    try {
      await ref
          .read(quizProvider.notifier)
          .syncPlayerProgress(
            roomId: roomId,
            participantId: participantId,
            sessionToken: token,
          );
      if (!mounted) return;
      final totalScore = ref.read(quizProvider).playerProgress?.totalScore;
      if (totalScore != null) {
        ref
            .read(roomProvider.notifier)
            .updateParticipantScore(participantId, totalScore);
      }
    } finally {
      _progressSyncInFlight = false;
    }
  }

  Future<void> _advancePersonalQuestion(int roomId) async {
    final room = ref.read(roomProvider);
    final participantId = room.currentParticipant?.id;
    final token = _sessionToken();

    if (participantId == null || token.isEmpty) return;

    final advanced = await ref
        .read(quizProvider.notifier)
        .advanceMyQuestion(
          roomId: roomId,
          participantId: participantId,
          sessionToken: token,
        );

    if (!mounted) return;

    if (advanced) {
      setState(() {
        _selectedOption = null;
        _hoveredOption = null;
      });
      ref.read(answerProvider.notifier).clearReveal();
      final totalScore = ref.read(quizProvider).playerProgress?.totalScore;
      if (totalScore != null) {
        ref
            .read(roomProvider.notifier)
            .updateParticipantScore(participantId, totalScore);
      }
      await _refreshLiveLeaderboard(roomId);
    }
  }

  /// Fully cleans up persisted session, cancels watchRoom & quiz streams,
  /// clears local provider state, and routes directly to Home (`/`) without
  /// bouncing through Lobby.
  Future<void> _returnHomeAndCleanup() async {
    if (_isReturningHome || !mounted) return;
    _isReturningHome = true;

    await ref.read(quizProvider.notifier).reset();
    ref.read(answerProvider.notifier).reset();
    await ref.read(roomProvider.notifier).cleanupSessionAndStreams();

    if (!mounted) return;
    if (widget.onBackToHome != null) {
      widget.onBackToHome!.call();
    } else {
      context.go(AppRoutes.home);
    }
  }

  void _navigateHomePreservingSession() {
    if (!mounted) return;
    if (widget.onBackToHome != null) {
      widget.onBackToHome!.call();
    } else {
      context.go(AppRoutes.home);
    }
  }

  String _formatGenreTitle(String genre) {
    if (genre.isEmpty) return genre;
    return genre[0].toUpperCase() + genre.substring(1);
  }

  String _sessionToken() {
    final room = ref.read(roomProvider);
    if (room.isHost) {
      return room.hostToken ?? '';
    }
    return room.currentParticipant?.sessionToken ?? room.sessionToken ?? '';
  }

  Future<void> _loadReveal(int roomId, int questionId) async {
    final room = ref.read(roomProvider);
    final participant = room.currentParticipant;
    if (participant?.id == null) return;

    await ref
        .read(answerProvider.notifier)
        .loadReveal(
          roomId: roomId,
          questionId: questionId,
          participantId: participant!.id!,
          sessionToken: _sessionToken(),
        );
    if (!mounted) return;
    await _refreshLiveLeaderboard(roomId);
  }

  Future<void> _loadLeaderboard(int roomId, int quizId) async {
    if (_leaderboardLoadInFlight || !mounted) return;

    final room = ref.read(roomProvider);
    final participant = room.currentParticipant;
    if (participant?.id == null || _sessionToken().isEmpty) return;

    _leaderboardLoadInFlight = true;
    try {
      await ref
          .read(answerProvider.notifier)
          .loadLeaderboard(
            roomId: roomId,
            quizId: quizId,
            participantId: participant!.id!,
            sessionToken: _sessionToken(),
          );
    } finally {
      _leaderboardLoadInFlight = false;
    }
  }

  Future<void> _submitAnswer({
    required int roomId,
    required int quizId,
    required int questionId,
  }) async {
    final room = ref.read(roomProvider);
    final participant = room.currentParticipant;
    if (participant?.id == null || _selectedOption == null) return;

    final success = await ref
        .read(answerProvider.notifier)
        .submitAnswer(
          roomId: roomId,
          quizId: quizId,
          questionId: questionId,
          participantId: participant!.id!,
          sessionToken: _sessionToken(),
          selectedOptionIndex: _selectedOption!,
        );

    if (!mounted) return;

    if (success) {
      await _syncPlayerProgress(roomId);
      if (!mounted) return;
      await _refreshLiveLeaderboard(roomId);
      if (!mounted) return;
      await _loadReveal(roomId, questionId);
    }
  }

  Future<void> _confirmEndQuiz({
    required int roomId,
    required String hostToken,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('End quiz now?'),
        content: const Text(
          'This ends the quiz for everyone and opens the final leaderboard.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          CoralGradientButton(
            label: 'End Quiz',
            expanded: false,
            height: 40,
            onPressed: () => Navigator.of(dialogContext).pop(true),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await ref
          .read(quizProvider.notifier)
          .endQuiz(roomId: roomId, hostToken: hostToken);
    }
  }

  @override
  Widget build(BuildContext context) {
    final roomState = ref.watch(roomProvider);
    final quizState = ref.watch(quizProvider);
    final answerState = ref.watch(answerProvider);

    ref.listen<QuizState>(quizProvider, (previous, next) {
      final roomId = ref.read(roomProvider).room?.id;

      final oldQuestionId = previous?.playerProgress?.question?.id;
      final newQuestionId = next.playerProgress?.question?.id;

      if (oldQuestionId != newQuestionId) {
        if (mounted) {
          setState(() {
            _selectedOption = null;
            _hoveredOption = null;
          });
        }
        ref.read(answerProvider.notifier).clearReveal();
        if (roomId != null) {
          _refreshLiveLeaderboard(roomId);
        }
      }

      if (previous?.lastStreamSyncTick != next.lastStreamSyncTick &&
          roomId != null &&
          next.quiz?.status == 'inProgress') {
        _refreshLiveLeaderboard(roomId);
      }

      if (next.quiz?.status == 'inProgress' &&
          next.playerProgress == null &&
          roomId != null) {
        _syncPlayerProgress(roomId);
      }

      if (next.quiz?.status == 'ended' && previous?.quiz?.status != 'ended') {
        _standingsPollTimer?.cancel();
        ref.read(roomProvider.notifier).closeStreamAndClearStorage();
        final quizId = next.quiz?.id;
        if (quizId != null && roomId != null) {
          _loadLeaderboard(roomId, quizId);
        }

        if (!_endCallbackCalled) {
          _endCallbackCalled = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) widget.onQuizEnded?.call();
          });
        }
      }
    });

    final room = roomState.room;
    final roomId = room?.id;
    final hostToken = roomState.hostToken ?? '';
    final isHost = roomState.isHost;
    final effectiveCode = room?.code ?? widget.roomCode.toUpperCase();
    final quizoraColors = context.quizoraColors;
    final textTheme = Theme.of(context).textTheme;
    final participants = roomState.participants;
    final quiz = quizState.quiz;
    final progress = quizState.playerProgress;
    final isQuizEnded = quiz?.status == 'ended';

    return Scaffold(
      backgroundColor: AppTheme.arenaCanvas,
      body: SafeArea(
        child: Column(
          children: [
            _buildArenaTopBar(
              roomCode: effectiveCode,
              roomId: roomId,
              genre: quiz?.genre ?? room?.selectedGenre,
              playerCount: participants.length,
              questionIndex: progress != null
                  ? progress.currentQuestionIndex + 1
                  : null,
              totalQuestions: progress?.totalQuestions ?? quiz?.totalQuestions,
              remainingSeconds: quizState.playerRemainingSeconds,
              timerProgress: quizState.playerTimerProgress,
              showTimer:
                  quiz?.status == 'inProgress' &&
                  progress != null &&
                  !progress.isCompleted,
              isQuizEnded: isQuizEnded,
              quizoraColors: quizoraColors,
            ),
            Expanded(
              child: _buildBody(
                roomId: roomId,
                hostToken: hostToken,
                isHost: isHost,
                roomState: roomState,
                quizState: quizState,
                answerState: answerState,
                quizoraColors: quizoraColors,
                textTheme: textTheme,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildArenaTopBar({
    required String roomCode,
    required int? roomId,
    required String? genre,
    required int playerCount,
    required int? questionIndex,
    required int? totalQuestions,
    required int remainingSeconds,
    required double timerProgress,
    required bool showTimer,
    required bool isQuizEnded,
    required QuizoraColors quizoraColors,
  }) {
    final isCritical = remainingSeconds <= 5;
    final isWarning =
        !isCritical && (remainingSeconds <= 10 || timerProgress <= 0.5);
    final ringColor = isCritical
        ? quizoraColors.wrong
        : isWarning
        ? quizoraColors.warning
        : AppTheme.selectPeriwinkle;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: const BoxDecoration(
        color: AppTheme.arenaCard,
        border: Border(
          bottom: BorderSide(color: AppTheme.arenaBorder),
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1180),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final narrow = constraints.maxWidth < 780;
              return Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 10,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: isQuizEnded
                            ? 'Return to Home'
                            : 'Back to Home',
                        onPressed: isQuizEnded
                            ? _returnHomeAndCleanup
                            : _navigateHomePreservingSession,
                        icon: const Icon(Icons.arrow_back_rounded),
                      ),
                      const SizedBox(width: 4),
                      const QuizoraLogoMark(title: 'Quizora Arena'),
                      const SizedBox(width: 12),
                      ArenaPill(
                        label: '#Room $roomCode',
                        leading: const Icon(
                          Icons.circle,
                          size: 8,
                          color: AppTheme.liveDot,
                        ),
                      ),
                      if (!narrow && genre != null && genre.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        ArenaPill(
                          label: 'Genre: ${_formatGenreTitle(genre)}',
                          leading: const Icon(
                            Icons.category_rounded,
                            size: 14,
                            color: AppTheme.peachTint,
                          ),
                        ),
                      ],
                    ],
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (showTimer &&
                          questionIndex != null &&
                          totalQuestions != null) ...[
                        Text(
                          'Question $questionIndex of $totalQuestions',
                          style: const TextStyle(
                            color: AppTheme.textMuted,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 12),
                        CountdownRing(
                          remainingSeconds: remainingSeconds,
                          progress: timerProgress,
                          color: ringColor,
                          size: 40,
                        ),
                        const SizedBox(width: 12),
                      ],
                      ArenaPill(
                        label: '$playerCount',
                        leading: const Icon(
                          Icons.groups_rounded,
                          size: 15,
                          color: AppTheme.textMuted,
                        ),
                      ),
                      if (roomId != null && !isQuizEnded) ...[
                        const SizedBox(width: 4),
                        IconButton(
                          tooltip: 'Sync Question',
                          onPressed: () => _syncAll(roomId),
                          icon: const Icon(
                            Icons.refresh_rounded,
                            color: AppTheme.textMuted,
                            size: 20,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildBody({
    required int? roomId,
    required String hostToken,
    required bool isHost,
    required RoomState roomState,
    required QuizState quizState,
    required AnswerState answerState,
    required QuizoraColors quizoraColors,
    required TextTheme textTheme,
  }) {
    if (quizState.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppTheme.selectPeriwinkle),
      );
    }

    if (roomId == null) {
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: _statusCard(
            icon: Icons.meeting_room_outlined,
            title: 'Room not loaded',
            message:
                'Return to Home to rejoin an active room or start a new one.',
            actionLabel: 'Return to Home',
            onAction: _returnHomeAndCleanup,
          ),
        ),
      );
    }

    final quiz = quizState.quiz;

    if (quiz == null || quiz.status == 'pending') {
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: _statusCard(
            icon: Icons.hourglass_top_rounded,
            title: 'Waiting for quiz to start',
            message: isHost
                ? 'Select a genre and start the quiz from the lobby.'
                : 'The host has not started the quiz yet.',
            actionLabel: 'Refresh',
            onAction: () => _syncAll(roomId),
          ),
        ),
      );
    }

    if (quiz.status == 'ended') {
      return _buildFinalResults(
        answerState,
        quizoraColors,
        textTheme,
        roomState.currentParticipant?.id,
      );
    }

    final progress = quizState.playerProgress;
    if (progress == null) {
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: _statusCard(
            icon: Icons.sync_rounded,
            title: 'Loading your question',
            message:
                quizState.errorMessage ??
                'Preparing your individual quiz progress.',
            actionLabel: 'Retry',
            onAction: () => _syncAll(roomId),
          ),
        ),
      );
    }

    final sidebar = _buildLiveStandingsSidebar(
      participants: roomState.participants,
      currentParticipantId: roomState.currentParticipant?.id,
    );

    if (progress.isCompleted) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= 900;
                final completedPanel = Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _statusCard(
                      icon: Icons.task_alt_rounded,
                      iconColor: quizoraColors.correct,
                      title: 'You completed the quiz!',
                      message:
                          'Your answers are locked in. Wait for the host to end the quiz to view final rankings.',
                      actionLabel: 'Refresh',
                      onAction: () => _syncAll(roomId),
                    ),
                    if (isHost) ...[
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: quizState.isActionInProgress
                            ? null
                            : () => _confirmEndQuiz(
                                roomId: roomId,
                                hostToken: hostToken,
                              ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: quizoraColors.wrong,
                          side: BorderSide(color: quizoraColors.wrongBorder),
                        ),
                        icon: const Icon(Icons.stop_circle_outlined, size: 18),
                        label: const Text('End Quiz for Everyone'),
                      ),
                    ],
                  ],
                );
                if (!wide) {
                  return Column(
                    children: [
                      completedPanel,
                      const SizedBox(height: 16),
                      sidebar,
                    ],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 7, child: completedPanel),
                    const SizedBox(width: 20),
                    Expanded(flex: 4, child: sidebar),
                  ],
                );
              },
            ),
          ),
        ),
      );
    }

    final question = progress.question;
    if (question == null) {
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: _statusCard(
            icon: Icons.sync_problem_rounded,
            title: 'Question unavailable',
            message:
                quizState.errorMessage ??
                'Could not load your current question.',
            actionLabel: 'Retry',
            onAction: () => _syncAll(roomId),
          ),
        ),
      );
    }

    final questionPanel = _buildQuestionPanel(
      roomId: roomId,
      quiz: quiz,
      progress: progress,
      question: question,
      hostToken: hostToken,
      isHost: isHost,
      quizState: quizState,
      answerState: answerState,
      quizoraColors: quizoraColors,
      textTheme: textTheme,
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1180),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 960;
              if (!wide) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    questionPanel,
                    const SizedBox(height: 20),
                    sidebar,
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 8, child: questionPanel),
                  const SizedBox(width: 24),
                  Expanded(flex: 4, child: sidebar),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildQuestionPanel({
    required int roomId,
    required Quiz quiz,
    required PlayerQuizState progress,
    required Question question,
    required String hostToken,
    required bool isHost,
    required QuizState quizState,
    required AnswerState answerState,
    required QuizoraColors quizoraColors,
    required TextTheme textTheme,
  }) {
    final questionId = question.id;
    final quizId = quiz.id;
    final alreadySubmitted =
        progress.selectedOptionIndex != null ||
        (questionId != null && answerState.hasSubmitted(questionId));
    final revealForThisQuestion =
        answerState.reveal != null &&
            answerState.reveal!.questionId == questionId
        ? answerState.reveal
        : null;

    final isTimeUp = quizState.isPlayerTimeUp;
    final remaining = quizState.playerRemainingSeconds;
    final timerRatio = quizState.playerTimerProgress;
    final isCritical = isTimeUp || remaining <= 5;
    final isWarning = !isCritical && (remaining <= 10 || timerRatio <= 0.5);
    final timerColor = isCritical
        ? quizoraColors.wrong
        : isWarning
        ? quizoraColors.warning
        : AppTheme.selectPeriwinkle;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (quizState.errorMessage != null) ...[
          _errorCard(quizState.errorMessage!, quizoraColors),
          const SizedBox(height: 12),
        ],
        if (answerState.errorMessage != null) ...[
          _errorCard(answerState.errorMessage!, quizoraColors),
          const SizedBox(height: 12),
        ],
        if (revealForThisQuestion != null)
          _buildRevealCard(
            revealForThisQuestion,
            quizoraColors,
            textTheme,
            submittedIndex: progress.selectedOptionIndex ?? _selectedOption,
          ),

        // Subtle timer bar beneath the Arena header
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: TweenAnimationBuilder<double>(
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOut,
            tween: Tween<double>(end: timerRatio),
            builder: (context, value, _) {
              return LinearProgressIndicator(
                value: value,
                minHeight: 5,
                color: timerColor,
                backgroundColor: AppTheme.arenaBorder,
              );
            },
          ),
        ),
        const SizedBox(height: 18),

        AnimatedSwitcher(
          duration: const Duration(milliseconds: 280),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (child, animation) {
            return FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0.04, 0),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            );
          },
          child: Column(
            key: ValueKey(
              'arena-q-${question.id ?? progress.currentQuestionIndex}',
            ),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Elevated question card
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppTheme.arenaCard,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppTheme.arenaBorder),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.22),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.selectPeriwinkleTint,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: AppTheme.selectPeriwinkle.withValues(
                                alpha: 0.5,
                              ),
                            ),
                          ),
                          child: Text(
                            '${question.points} pts',
                            style: const TextStyle(
                              color: AppTheme.selectPeriwinkle,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _formatGenreTitle(quiz.genre),
                          style: const TextStyle(
                            color: AppTheme.textMuted,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      question.prompt,
                      style: textTheme.headlineSmall?.copyWith(
                        color: AppTheme.textPrimary,
                        fontWeight: FontWeight.w700,
                        height: 1.32,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),
              Text(
                alreadySubmitted ? 'Answer recorded' : 'Select an answer',
                style: const TextStyle(
                  color: AppTheme.textMuted,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.4,
                ),
              ),
              const SizedBox(height: 10),

              // Wide horizontal A/B/C/D option tiles
              ...List.generate(question.options.length, (index) {
                final label = index < _optionLabels.length
                    ? _optionLabels[index]
                    : '${index + 1}';

                final isSelected =
                    (progress.selectedOptionIndex ?? _selectedOption) == index;
                final isCorrectRevealed =
                    revealForThisQuestion != null &&
                    revealForThisQuestion.correctOptionIndex == index;
                final isWrongSelection =
                    revealForThisQuestion != null &&
                    isSelected &&
                    revealForThisQuestion.correctOptionIndex != index;
                final canTap =
                    !alreadySubmitted && !isTimeUp && !answerState.isSubmitting;
                final isHovered = canTap && _hoveredOption == index;

                Color tileBg = AppTheme.arenaCard;
                Color borderColor = AppTheme.arenaBorder;
                Color badgeBg = AppTheme.arenaCardSubtle;
                Color badgeBorder = AppTheme.arenaBorder;
                Color badgeFg = AppTheme.textMuted;
                double borderWidth = 1.1;
                List<BoxShadow>? shadows;
                IconData? trailingIcon;
                Color? trailingColor;

                if (isCorrectRevealed) {
                  tileBg = quizoraColors.correctContainer;
                  borderColor = quizoraColors.correct;
                  badgeBg = quizoraColors.correct.withValues(alpha: 0.22);
                  badgeBorder = quizoraColors.correct;
                  badgeFg = quizoraColors.correct;
                  borderWidth = 1.6;
                  trailingIcon = Icons.check_circle_rounded;
                  trailingColor = quizoraColors.correct;
                } else if (isWrongSelection) {
                  tileBg = quizoraColors.wrongContainer;
                  borderColor = quizoraColors.wrong;
                  badgeBg = quizoraColors.wrong.withValues(alpha: 0.22);
                  badgeBorder = quizoraColors.wrong;
                  badgeFg = quizoraColors.wrong;
                  borderWidth = 1.6;
                  trailingIcon = Icons.cancel_rounded;
                  trailingColor = quizoraColors.wrong;
                } else if (isSelected) {
                  tileBg = AppTheme.selectPeriwinkleTint;
                  borderColor = AppTheme.selectPeriwinkle;
                  badgeBg = AppTheme.selectPeriwinkle;
                  badgeBorder = AppTheme.selectPeriwinkle;
                  badgeFg = Colors.white;
                  borderWidth = 1.8;
                  shadows = [
                    BoxShadow(
                      color: AppTheme.selectPeriwinkle.withValues(alpha: 0.28),
                      blurRadius: 16,
                    ),
                  ];
                  trailingIcon = Icons.check_circle_rounded;
                  trailingColor = AppTheme.selectPeriwinkle;
                } else if (isHovered) {
                  tileBg = const Color(0xFF232B3D);
                  borderColor = const Color(0xFF455370);
                  badgeFg = AppTheme.textPrimary;
                }

                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: MouseRegion(
                    cursor: canTap
                        ? SystemMouseCursors.click
                        : SystemMouseCursors.basic,
                    onEnter: canTap
                        ? (_) => setState(() => _hoveredOption = index)
                        : null,
                    onExit: canTap
                        ? (_) {
                            if (_hoveredOption == index) {
                              setState(() => _hoveredOption = null);
                            }
                          }
                        : null,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      curve: Curves.easeOut,
                      transform: Matrix4.translationValues(
                        0,
                        isHovered ? -1.5 : 0,
                        0,
                      ),
                      decoration: BoxDecoration(
                        color: tileBg,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: borderColor,
                          width: borderWidth,
                        ),
                        boxShadow: shadows,
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: canTap
                              ? () => setState(() => _selectedOption = index)
                              : null,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            child: Row(
                              children: [
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 160),
                                  width: 34,
                                  height: 34,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: badgeBg,
                                    borderRadius: BorderRadius.circular(9),
                                    border: Border.all(color: badgeBorder),
                                  ),
                                  child: Text(
                                    label,
                                    style: TextStyle(
                                      color: badgeFg,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13.5,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Text(
                                    question.options[index],
                                    style: TextStyle(
                                      color: AppTheme.textPrimary,
                                      fontSize: 15,
                                      fontWeight:
                                          isSelected || isCorrectRevealed
                                          ? FontWeight.w600
                                          : FontWeight.w400,
                                    ),
                                  ),
                                ),
                                if (trailingIcon != null) ...[
                                  const SizedBox(width: 10),
                                  Icon(
                                    trailingIcon,
                                    color: trailingColor,
                                    size: 20,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        ),

        const SizedBox(height: 12),

        if (!alreadySubmitted)
          CoralGradientButton(
            label: answerState.isSubmitting ? 'Submitting...' : 'Submit Answer',
            icon: Icons.send_rounded,
            isLoading: answerState.isSubmitting,
            onPressed:
                _selectedOption == null ||
                    isTimeUp ||
                    answerState.isSubmitting ||
                    questionId == null ||
                    quizId == null
                ? null
                : () => _submitAnswer(
                    roomId: roomId,
                    quizId: quizId,
                    questionId: questionId,
                  ),
          )
        else
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: quizoraColors.correctContainer,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: quizoraColors.correctBorder),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.check_circle_rounded,
                  color: quizoraColors.correct,
                  size: 20,
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Your answer has been recorded.',
                    style: TextStyle(
                      color: AppTheme.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),

        if (isTimeUp && !alreadySubmitted) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: quizoraColors.warningContainer,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: quizoraColors.warningBorder),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.timer_off_rounded,
                  color: quizoraColors.warning,
                  size: 20,
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    "Time's up! You can move to your next question.",
                    style: TextStyle(color: AppTheme.textPrimary),
                  ),
                ),
              ],
            ),
          ),
        ],

        if (alreadySubmitted || isTimeUp) ...[
          const SizedBox(height: 12),
          Row(
            children: [
              if (questionId != null &&
                  answerState.reveal?.questionId != questionId) ...[
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _loadReveal(roomId, questionId),
                    icon: const Icon(Icons.visibility_rounded, size: 18),
                    label: const Text('Reveal Answer'),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: CoralGradientButton(
                  label: quizState.isActionInProgress
                      ? 'Loading...'
                      : quizState.isLastPlayerQuestion
                      ? 'Finish Your Quiz'
                      : 'Next Question',
                  icon: Icons.arrow_forward_rounded,
                  isLoading: quizState.isActionInProgress,
                  onPressed: quizState.isActionInProgress
                      ? null
                      : () => _advancePersonalQuestion(roomId),
                ),
              ),
            ],
          ),
        ],

        if (isHost) ...[
          const SizedBox(height: 18),
          Align(
            alignment: Alignment.centerRight,
            child: OutlinedButton.icon(
              onPressed: quizState.isActionInProgress
                  ? null
                  : () => _confirmEndQuiz(roomId: roomId, hostToken: hostToken),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 42),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                foregroundColor: quizoraColors.wrong,
                side: BorderSide(color: quizoraColors.wrongBorder),
              ),
              icon: const Icon(Icons.stop_circle_outlined, size: 18),
              label: const Text('End Quiz for Everyone'),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildLiveStandingsSidebar({
    required List<Participant> participants,
    required int? currentParticipantId,
  }) {
    final sorted = List<Participant>.from(participants)
      ..sort((a, b) => b.score.compareTo(a.score));

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.arenaCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.arenaBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.leaderboard_rounded,
                size: 18,
                color: AppTheme.peachTint,
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Leaderboard',
                  style: TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              ArenaPill(
                label: '${sorted.length} live',
                backgroundColor: AppTheme.arenaCardSubtle,
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (sorted.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Text(
                'Waiting for player scores...',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppTheme.textMuted, fontSize: 13),
              ),
            )
          else
            ...List.generate(sorted.length, (index) {
              final p = sorted[index];
              final rank = index + 1;
              final isMe = p.id != null && p.id == currentParticipantId;
              final isTop = rank == 1;

              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: isMe
                      ? AppTheme.selectPeriwinkleTint
                      : isTop
                      ? const Color(0xFF26232B)
                      : AppTheme.arenaCardSubtle,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isMe
                        ? AppTheme.selectPeriwinkle.withValues(alpha: 0.65)
                        : isTop
                        ? AppTheme.warningAmber.withValues(alpha: 0.45)
                        : AppTheme.arenaBorder,
                  ),
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 24,
                      child: Text(
                        '$rank',
                        style: TextStyle(
                          color: isTop
                              ? AppTheme.warningAmber
                              : AppTheme.textMuted,
                          fontWeight: FontWeight.w700,
                          fontSize: 13.5,
                        ),
                      ),
                    ),
                    CircleAvatar(
                      radius: 15,
                      backgroundColor: isTop
                          ? AppTheme.warningAmber.withValues(alpha: 0.18)
                          : AppTheme.selectPeriwinkleTint,
                      foregroundColor: isTop
                          ? AppTheme.warningAmber
                          : AppTheme.selectPeriwinkle,
                      child: Text(
                        p.displayName.isNotEmpty
                            ? p.displayName[0].toUpperCase()
                            : '?',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        isMe ? '${p.displayName} (You)' : p.displayName,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.arenaCard,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppTheme.arenaBorder),
                      ),
                      child: Text(
                        '${p.score} pts',
                        style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _buildFinalResults(
    AnswerState state,
    QuizoraColors quizoraColors,
    TextTheme textTheme,
    int? currentParticipantId,
  ) {
    if (state.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppTheme.selectPeriwinkle),
      );
    }

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Trophy header
              Center(
                child: Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    color: quizoraColors.warningContainer,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppTheme.warningAmber.withValues(alpha: 0.55),
                    ),
                  ),
                  child: const Icon(
                    Icons.emoji_events_rounded,
                    size: 38,
                    color: AppTheme.warningAmber,
                  ),
                ),
              ).animate().scale(duration: 320.ms),
              const SizedBox(height: 14),
              Text(
                'Final Leaderboard',
                textAlign: TextAlign.center,
                style: textTheme.headlineMedium?.copyWith(
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Thanks for playing Quizora Arena!',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppTheme.textMuted, fontSize: 14),
              ),
              const SizedBox(height: 24),

              if (state.leaderboard.isEmpty)
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppTheme.arenaCard,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppTheme.arenaBorder),
                  ),
                  child: Text(
                    state.errorMessage ??
                        'Quiz ended. Final rankings are unavailable right now.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppTheme.textMuted),
                  ),
                )
              else
                ...state.leaderboard.map((entry) {
                  final isWinner = entry.rank == 1;
                  final isMe = entry.participantId == currentParticipantId;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: isWinner
                          ? const Color(0xFF262332)
                          : isMe
                          ? AppTheme.selectPeriwinkleTint
                          : AppTheme.arenaCard,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isWinner
                            ? AppTheme.warningAmber.withValues(alpha: 0.65)
                            : isMe
                            ? AppTheme.selectPeriwinkle.withValues(alpha: 0.65)
                            : AppTheme.arenaBorder,
                        width: isWinner || isMe ? 1.5 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: isWinner
                                ? quizoraColors.warningContainer
                                : AppTheme.arenaCardSubtle,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isWinner
                                  ? AppTheme.warningAmber.withValues(alpha: 0.6)
                                  : AppTheme.arenaBorder,
                            ),
                          ),
                          child: Text(
                            '#${entry.rank}',
                            style: TextStyle(
                              color: isWinner
                                  ? AppTheme.warningAmber
                                  : AppTheme.textMuted,
                              fontWeight: FontWeight.w800,
                              fontSize: 13.5,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        CircleAvatar(
                          radius: 19,
                          backgroundColor: isWinner
                              ? AppTheme.coralStart.withValues(alpha: 0.2)
                              : AppTheme.selectPeriwinkleTint,
                          foregroundColor: isWinner
                              ? AppTheme.peachTint
                              : AppTheme.selectPeriwinkle,
                          child: Text(
                            entry.displayName.isNotEmpty
                                ? entry.displayName[0].toUpperCase()
                                : '?',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isMe
                                    ? '${entry.displayName} (You)'
                                    : entry.displayName,
                                style: const TextStyle(
                                  color: AppTheme.textPrimary,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '${entry.correctAnswers} correct • '
                                '${entry.incorrectAnswers} incorrect • '
                                '${entry.unanswered} unanswered',
                                style: const TextStyle(
                                  color: AppTheme.textMuted,
                                  fontSize: 12.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.arenaCardSubtle,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppTheme.arenaBorder),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${entry.score}',
                                style: const TextStyle(
                                  color: AppTheme.textPrimary,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const Text(
                                'pts',
                                style: TextStyle(
                                  color: AppTheme.textMuted,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: (50 * entry.rank).ms);
                }),

              const SizedBox(height: 22),

              // Bottom dock: single primary Return to Home button (no Lobby detour)
              LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= 560;
                  return Align(
                    alignment: wide ? Alignment.centerRight : Alignment.center,
                    child: SizedBox(
                      width: wide ? 220 : double.infinity,
                      child: CoralGradientButton(
                        label: 'Return to Home',
                        icon: Icons.home_rounded,
                        onPressed: _returnHomeAndCleanup,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRevealCard(
    QuestionReveal reveal,
    QuizoraColors quizoraColors,
    TextTheme textTheme, {
    int? submittedIndex,
  }) {
    final correctIndex = reveal.correctOptionIndex;
    final correctAnswer =
        correctIndex >= 0 && correctIndex < reveal.options.length
        ? reveal.options[correctIndex]
        : 'Correct answer unavailable';
    final wasWrong = submittedIndex != null && submittedIndex != correctIndex;
    final accentColor = wasWrong ? quizoraColors.wrong : quizoraColors.correct;
    final bgColor = wasWrong
        ? quizoraColors.wrongContainer
        : quizoraColors.correctContainer;
    final borderColor = wasWrong
        ? quizoraColors.wrongBorder
        : quizoraColors.correctBorder;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                wasWrong ? Icons.cancel_rounded : Icons.check_circle_rounded,
                color: accentColor,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  wasWrong ? 'Not quite right' : 'Correct!',
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Correct answer: $correctAnswer',
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.w600,
              fontSize: 13.5,
            ),
          ),
          if (reveal.explanation != null &&
              reveal.explanation!.trim().isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              reveal.explanation!,
              style: const TextStyle(
                color: AppTheme.textMuted,
                fontSize: 13,
              ),
            ),
          ],
        ],
      ),
    ).animate().fadeIn(duration: 240.ms);
  }

  Widget _errorCard(String message, QuizoraColors quizoraColors) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: quizoraColors.wrongContainer,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: quizoraColors.wrongBorder),
      ),
      child: Text(
        message,
        style: TextStyle(color: quizoraColors.wrong, fontSize: 13),
      ),
    );
  }

  Widget _statusCard({
    required IconData icon,
    required String title,
    required String message,
    Color? iconColor,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return Container(
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        color: AppTheme.arenaCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.arenaBorder),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 44,
            color: iconColor ?? AppTheme.selectPeriwinkle,
          ),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 19,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppTheme.textMuted, fontSize: 13.5),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 18),
            CoralGradientButton(
              label: actionLabel,
              icon: Icons.arrow_forward_rounded,
              expanded: false,
              onPressed: onAction,
            ),
          ],
        ],
      ),
    );
  }
}
