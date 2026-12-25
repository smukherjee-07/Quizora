import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:live_quiz_arena_client/live_quiz_arena_client.dart';

import '../../providers/answer_provider.dart';
import '../../providers/quiz_provider.dart';
import '../../providers/room_provider.dart';

class QuestionScreen extends ConsumerStatefulWidget {
  const QuestionScreen({
    super.key,
    required this.roomCode,
    this.onQuizEnded,
    this.onBackToLobby,
  });

  final String roomCode;
  final VoidCallback? onQuizEnded;
  final VoidCallback? onBackToLobby;

  @override
  ConsumerState<QuestionScreen> createState() => _QuestionScreenState();
}

class _QuestionScreenState extends ConsumerState<QuestionScreen> {
  static const _optionLabels = ['A', 'B', 'C', 'D'];

  int? _selectedOption;
  bool _leaderboardLoadInFlight = false;
  bool _endCallbackCalled = false;
  bool _progressSyncInFlight = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;

      final roomId = ref.read(roomProvider).room?.id;
      if (roomId != null) {
        await _syncAll(roomId);
      }
    });
  }

  Future<void> _syncAll(int roomId) async {
    await ref.read(quizProvider.notifier).syncQuizState(roomId);
    if (!mounted) return;

    final quiz = ref.read(quizProvider).quiz;
    if (quiz?.status == 'ended' && quiz?.id != null) {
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
      setState(() => _selectedOption = null);
      ref.read(answerProvider.notifier).clearReveal();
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
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Answer submitted successfully!'),
          duration: Duration(seconds: 2),
        ),
      );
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
          'This will end the quiz and close the room for all participants.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('End Quiz'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final ended = await ref
          .read(quizProvider.notifier)
          .endQuiz(
            roomId: roomId,
            hostToken: hostToken,
          );

      if (ended && mounted) {
        widget.onQuizEnded?.call();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final roomState = ref.watch(roomProvider);
    final quizState = ref.watch(quizProvider);
    final answerState = ref.watch(answerProvider);

    // React to global quiz lifecycle, but track each player's question separately.
    ref.listen<QuizState>(quizProvider, (previous, next) {
      final roomId = ref.read(roomProvider).room?.id;

      final oldQuestionId = previous?.playerProgress?.question?.id;
      final newQuestionId = next.playerProgress?.question?.id;

      if (oldQuestionId != newQuestionId) {
        if (mounted) setState(() => _selectedOption = null);
        ref.read(answerProvider.notifier).clearReveal();
      }

      if (next.quiz?.status == 'inProgress' &&
          next.playerProgress == null &&
          roomId != null) {
        _syncPlayerProgress(roomId);
      }

      if (next.quiz?.status == 'ended' && previous?.quiz?.status != 'ended') {
        final quizId = next.quiz?.id;
        if (quizId != null && roomId != null) {
          _loadLeaderboard(roomId, quizId);
        }

        if (!_endCallbackCalled) {
          _endCallbackCalled = true;
          WidgetsBinding.instance.addPostFrameCallback((_) async {
            if (mounted) widget.onQuizEnded?.call();
          });
        }
      }
    });
    final room = roomState.room;
    final roomId = room?.id;
    final hostToken = roomState.hostToken ?? '';
    final isHost = roomState.isHost;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Quiz | ${room?.code ?? widget.roomCode.toUpperCase()}',
        ),
        actions: [
          if (roomId != null)
            IconButton(
              tooltip: 'Sync Question',
              onPressed: () => _syncAll(roomId),
              icon: const Icon(Icons.refresh_rounded),
            ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: _buildBody(
              roomId: roomId,
              hostToken: hostToken,
              isHost: isHost,
              quizState: quizState,
              answerState: answerState,
              colorScheme: colorScheme,
              textTheme: textTheme,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody({
    required int? roomId,
    required String hostToken,
    required bool isHost,
    required QuizState quizState,
    required AnswerState answerState,
    required ColorScheme colorScheme,
    required TextTheme textTheme,
  }) {
    if (quizState.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (roomId == null) {
      return _statusCard(
        icon: Icons.meeting_room_outlined,
        title: 'Room not loaded',
        message: 'Return to the Lobby and join a room.',
        colorScheme: colorScheme,
        textTheme: textTheme,
        actionLabel: 'Back to Lobby',
        onAction: widget.onBackToLobby,
      );
    }

    final quiz = quizState.quiz;

    if (quiz == null || quiz.status == 'pending') {
      return _statusCard(
        icon: Icons.hourglass_top_rounded,
        title: 'Waiting for quiz to start',
        message: isHost
            ? 'Select a genre and start the quiz.'
            : 'The host has not started the quiz yet.',
        colorScheme: colorScheme,
        textTheme: textTheme,
        actionLabel: 'Refresh',
        onAction: () => _syncAll(roomId),
      );
    }

    if (quiz.status == 'ended') {
      return _buildFinalResults(
        answerState,
        colorScheme,
        textTheme,
        roomId,
        quiz.id!,
      );
    }

    final progress = quizState.playerProgress;

    if (progress == null) {
      return _statusCard(
        icon: Icons.sync_rounded,
        title: 'Loading your question',
        message:
            quizState.errorMessage ??
            'Preparing your individual quiz progress.',
        colorScheme: colorScheme,
        textTheme: textTheme,
        actionLabel: 'Retry',
        onAction: () => _syncAll(roomId),
      );
    }

    if (progress.isCompleted) {
      return ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _statusCard(
            icon: Icons.task_alt_rounded,
            title: 'You completed the quiz!',
            message:
                'Your answers have been recorded. Wait for the host to end the quiz to see the final leaderboard.',
            colorScheme: colorScheme,
            textTheme: textTheme,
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
              icon: const Icon(Icons.stop_circle_outlined),
              label: const Text('End Quiz for Everyone'),
            ),
          ],
        ],
      );
    }

    final question = progress.question;

    if (question == null) {
      return _statusCard(
        icon: Icons.sync_problem_rounded,
        title: 'Question unavailable',
        message:
            quizState.errorMessage ?? 'Could not load your current question.',
        colorScheme: colorScheme,
        textTheme: textTheme,
        actionLabel: 'Retry',
        onAction: () => _syncAll(roomId),
      );
    }

    final questionId = question.id;
    final quizId = quiz.id;
    final alreadySubmitted =
        progress.selectedOptionIndex != null ||
        (questionId != null && answerState.hasSubmitted(questionId));

    final isTimeUp = quizState.isPlayerTimeUp;
    final isUrgent = quizState.playerRemainingSeconds <= 5;
    final timerColor = isTimeUp || isUrgent
        ? colorScheme.error
        : colorScheme.primary;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        if (quizState.errorMessage != null)
          _errorCard(quizState.errorMessage!, colorScheme),

        if (answerState.errorMessage != null)
          _errorCard(answerState.errorMessage!, colorScheme),

        if (answerState.reveal != null &&
            answerState.reveal!.questionId == questionId)
          _buildRevealCard(answerState.reveal!, colorScheme, textTheme),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Chip(
              avatar: const Icon(Icons.category_rounded, size: 16),
              label: Text(_formatGenreTitle(quiz.genre)),
            ),
            Text(
              'Question ${progress.currentQuestionIndex + 1} of ${progress.totalQuestions}',
              style: textTheme.labelLarge,
            ),
            Chip(
              avatar: Icon(Icons.timer_rounded, size: 16, color: timerColor),
              label: Text(
                isTimeUp ? "Time's up" : '${quizState.playerRemainingSeconds}s',
                style: TextStyle(
                  color: timerColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: quizState.playerTimerProgress,
            minHeight: 8,
            color: timerColor,
            backgroundColor: colorScheme.surfaceContainerHighest,
          ),
        ),

        const SizedBox(height: 20),

        Card(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${question.points} points',
                  style: textTheme.labelMedium?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  question.prompt,
                  style: textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ).animate().fadeIn(duration: 250.ms),

        const SizedBox(height: 16),

        Text(
          alreadySubmitted ? 'Answer submitted' : 'Choose your answer',
          style: textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 10),

        ...List.generate(question.options.length, (index) {
          final label = index < _optionLabels.length
              ? _optionLabels[index]
              : '${index + 1}';

          final selected = _selectedOption == index;

          return Card(
            color: selected ? colorScheme.primaryContainer : null,
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              enabled:
                  !alreadySubmitted && !isTimeUp && !answerState.isSubmitting,
              onTap: () {
                setState(() => _selectedOption = index);
              },
              leading: CircleAvatar(
                backgroundColor: selected
                    ? colorScheme.primary
                    : colorScheme.primaryContainer,
                foregroundColor: selected
                    ? colorScheme.onPrimary
                    : colorScheme.onPrimaryContainer,
                child: Text(label),
              ),
              title: Text(question.options[index]),
              trailing: selected
                  ? Icon(Icons.check_circle, color: colorScheme.primary)
                  : null,
            ),
          ).animate().fadeIn(delay: (50 * index).ms);
        }),

        const SizedBox(height: 10),

        if (!alreadySubmitted)
          FilledButton.icon(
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
            icon: answerState.isSubmitting
                ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.send_rounded),
            label: Text(
              answerState.isSubmitting ? 'Submitting...' : 'Submit Answer',
            ),
          )
        else
          const Card(
            child: ListTile(
              leading: Icon(Icons.check_circle, color: Colors.green),
              title: Text('Your answer has been recorded'),
              subtitle: Text('You cannot submit another answer.'),
            ),
          ),

        if (isTimeUp && !alreadySubmitted)
          const Card(
            child: ListTile(
              leading: Icon(Icons.timer_off),
              title: Text("Time's up"),
              subtitle: Text('You can now move to your next question.'),
            ),
          ),

        if (alreadySubmitted || isTimeUp) ...[
          if (questionId != null &&
              answerState.reveal?.questionId != questionId) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => _loadReveal(roomId, questionId),
              icon: const Icon(Icons.visibility_rounded),
              label: const Text('Reveal Answer'),
            ),
          ],
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: quizState.isActionInProgress
                ? null
                : () => _advancePersonalQuestion(roomId),
            icon: quizState.isActionInProgress
                ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.arrow_forward_rounded),
            label: Text(
              quizState.isActionInProgress
                  ? 'Loading...'
                  : quizState.isLastPlayerQuestion
                  ? 'Finish Your Quiz'
                  : 'Next Question',
            ),
          ),
        ],

        if (isHost) ...[
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: quizState.isActionInProgress
                ? null
                : () => _confirmEndQuiz(
                    roomId: roomId,
                    hostToken: hostToken,
                  ),
            icon: const Icon(Icons.stop_circle_outlined),
            label: const Text('End Quiz for Everyone'),
          ),
        ],
      ],
    );
  }

  Widget _buildFinalResults(
    AnswerState state,
    ColorScheme colorScheme,
    TextTheme textTheme,
    int roomId,
    int quizId,
  ) {
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.leaderboard.isEmpty) {
      return _statusCard(
        icon: Icons.emoji_events_outlined,
        title: 'Quiz ended',
        message:
            state.errorMessage ?? 'The final leaderboard is not available yet.',
        colorScheme: colorScheme,
        textTheme: textTheme,
        actionLabel: 'Back to Lobby',
        onAction: widget.onBackToLobby,
      );
    }

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Icon(
          Icons.emoji_events_rounded,
          size: 64,
          color: colorScheme.primary,
        ),
        const SizedBox(height: 12),
        Text(
          'Final Leaderboard',
          textAlign: TextAlign.center,
          style: textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 20),

        if (state.reveal != null)
          _buildRevealCard(state.reveal!, colorScheme, textTheme),

        const SizedBox(height: 12),

        ...state.leaderboard.map((entry) {
          final isWinner = entry.rank == 1;

          return Card(
            color: isWinner ? colorScheme.primaryContainer : null,
            child: ListTile(
              leading: CircleAvatar(
                child: Text('${entry.rank}'),
              ),
              title: Text(
                entry.displayName,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                '${entry.correctAnswers} correct | ${entry.incorrectAnswers} incorrect | ${entry.unanswered} unanswered',
              ),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${entry.score}',
                    style: textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'points',
                    style: textTheme.labelSmall,
                  ),
                ],
              ),
            ),
          );
        }),

        const SizedBox(height: 20),

        OutlinedButton.icon(
          onPressed: widget.onBackToLobby,
          icon: const Icon(Icons.meeting_room_outlined),
          label: const Text('Back to Lobby'),
        ),
      ],
    );
  }

  Widget _buildRevealCard(
    QuestionReveal reveal,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    final correctIndex = reveal.correctOptionIndex;
    final correctAnswer =
        correctIndex >= 0 && correctIndex < reveal.options.length
        ? reveal.options[correctIndex]
        : 'Correct answer unavailable';

    return Card(
      color: colorScheme.secondaryContainer,
      margin: const EdgeInsets.only(bottom: 18),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.check_circle_rounded,
                  color: colorScheme.onSecondaryContainer,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Correct Answer Revealed',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSecondaryContainer,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              reveal.prompt,
              style: textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w600,
                color: colorScheme.onSecondaryContainer,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: colorScheme.primary),
              ),
              child: Row(
                children: [
                  Icon(Icons.check_circle, color: colorScheme.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      correctAnswer,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (reveal.explanation != null &&
                reveal.explanation!.trim().isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                'Explanation',
                style: textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onSecondaryContainer,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                reveal.explanation!,
                style: TextStyle(
                  color: colorScheme.onSecondaryContainer,
                ),
              ),
            ],
          ],
        ),
      ),
    ).animate().fadeIn(duration: 300.ms);
  }

  Widget _errorCard(String message, ColorScheme colorScheme) {
    return Card(
      color: colorScheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Text(
          message,
          style: TextStyle(color: colorScheme.onErrorContainer),
        ),
      ),
    );
  }

  Widget _statusCard({
    required IconData icon,
    required String title,
    required String message,
    required ColorScheme colorScheme,
    required TextTheme textTheme,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 48, color: colorScheme.primary),
              const SizedBox(height: 12),
              Text(
                title,
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium,
              ),
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: onAction,
                  icon: const Icon(Icons.arrow_forward_rounded),
                  label: Text(actionLabel),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
