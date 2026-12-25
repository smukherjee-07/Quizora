import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/quiz_provider.dart';
import '../../providers/room_provider.dart';

/// Live question screen for Person 2's quiz flow.
///
/// Renders the active question prompt and choices (with server-only answer
/// fields excluded by Serverpod), a server-synced countdown timer derived from
/// `quiz.questionEndsAt`, and host controls for advancing or ending the quiz.
///
/// Answer submission and scoring will be wired by Person 3 (`answer_endpoint`).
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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final roomId = ref.read(roomProvider).room?.id;
      if (roomId != null) {
        ref.read(quizProvider.notifier).syncQuizState(roomId);
      }
    });
  }

  String _formatGenreTitle(String genre) {
    if (genre.isEmpty) return genre;
    return genre[0].toUpperCase() + genre.substring(1);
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
          .endQuiz(roomId: roomId, hostToken: hostToken);
      if (ended && mounted) {
        widget.onQuizEnded?.call();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final roomState = ref.watch(roomProvider);
    final quizState = ref.watch(quizProvider);
    final room = roomState.room;
    final roomId = room?.id;
    final hostToken = roomState.hostToken ?? '';
    final isHost = roomState.isHost;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final effectiveCode = room?.code ?? widget.roomCode.toUpperCase();

    return Scaffold(
      appBar: AppBar(
        title: Text('Quiz • $effectiveCode'),
        actions: [
          if (roomId != null)
            IconButton(
              tooltip: 'Sync Question',
              onPressed: () =>
                  ref.read(quizProvider.notifier).syncQuizState(roomId),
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
    required ColorScheme colorScheme,
    required TextTheme textTheme,
  }) {
    if (quizState.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (roomId == null) {
      return _buildStatusCard(
        icon: Icons.meeting_room_outlined,
        title: 'Room not loaded',
        message: 'Return to the Lobby and join a room to view questions.',
        colorScheme: colorScheme,
        textTheme: textTheme,
        actionLabel: widget.onBackToLobby == null ? null : 'Back to Lobby',
        onAction: widget.onBackToLobby,
      );
    }

    final quiz = quizState.quiz;
    if (quiz == null || quiz.status == 'pending') {
      return _buildStatusCard(
        icon: Icons.hourglass_top_rounded,
        title: 'Waiting for quiz to start',
        message: isHost
            ? 'Select a genre and start the quiz to display the first question.'
            : 'The host has not started the quiz yet.',
        colorScheme: colorScheme,
        textTheme: textTheme,
        actionLabel: 'Refresh',
        onAction: () => ref.read(quizProvider.notifier).syncQuizState(roomId),
      );
    }

    if (quiz.status == 'ended') {
      return _buildStatusCard(
        icon: Icons.emoji_events_rounded,
        title: 'Quiz ended',
        message:
            '${_formatGenreTitle(quiz.genre)} quiz is complete. '
            'Final rankings will appear on the leaderboard.',
        colorScheme: colorScheme,
        textTheme: textTheme,
        actionLabel: widget.onBackToLobby == null ? null : 'Back to Lobby',
        onAction: widget.onBackToLobby,
      );
    }

    final question = quizState.currentQuestion;
    if (question == null) {
      return _buildStatusCard(
        icon: Icons.sync_problem_rounded,
        title: 'Question unavailable',
        message:
            quizState.errorMessage ??
            'Could not load the active question from the server.',
        colorScheme: colorScheme,
        textTheme: textTheme,
        actionLabel: 'Retry',
        onAction: () => ref.read(quizProvider.notifier).syncQuizState(roomId),
      );
    }

    final isUrgent = quizState.remainingSeconds <= 5;
    final timerColor = quizState.isTimeUp || isUrgent
        ? colorScheme.error
        : colorScheme.primary;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        if (quizState.errorMessage != null) ...[
          Card(
            color: colorScheme.errorContainer,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Icon(
                    Icons.error_outline_rounded,
                    color: colorScheme.onErrorContainer,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      quizState.errorMessage!,
                      style: TextStyle(color: colorScheme.onErrorContainer),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Dismiss',
                    onPressed: () =>
                        ref.read(quizProvider.notifier).clearError(),
                    icon: Icon(
                      Icons.close_rounded,
                      color: colorScheme.onErrorContainer,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Chip(
              avatar: const Icon(Icons.category_rounded, size: 16),
              label: Text(_formatGenreTitle(quiz.genre)),
            ),
            Text(
              'Question ${quiz.currentQuestionIndex + 1} of '
              '${quiz.totalQuestions}',
              style: textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            Chip(
              avatar: Icon(Icons.timer_rounded, size: 16, color: timerColor),
              label: Text(
                quizState.isTimeUp
                    ? "Time's up"
                    : '${quizState.remainingSeconds}s',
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
            value: quizState.timerProgress,
            minHeight: 8,
            color: timerColor,
            backgroundColor: colorScheme.surfaceContainerHighest,
          ),
        ),
        const SizedBox(height: 20),
        Card(
              key: ValueKey('question-card-${question.id}'),
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${question.points} pts',
                      style: textTheme.labelMedium?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      question.prompt,
                      style: textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            )
            .animate(key: ValueKey('anim-prompt-${question.id}'))
            .fadeIn(duration: 240.ms)
            .slideY(begin: 0.05, end: 0),
        const SizedBox(height: 16),
        ...List.generate(question.options.length, (index) {
          final label = index < _optionLabels.length
              ? _optionLabels[index]
              : '${index + 1}';
          return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  leading: CircleAvatar(
                    backgroundColor: colorScheme.primaryContainer,
                    foregroundColor: colorScheme.onPrimaryContainer,
                    child: Text(
                      label,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  title: Text(
                    question.options[index],
                    style: textTheme.bodyLarge,
                  ),
                ),
              )
              .animate(key: ValueKey('anim-opt-${question.id}-$index'))
              .fadeIn(delay: (60 * index).ms, duration: 200.ms);
        }),
        if (quizState.isTimeUp) ...[
          const SizedBox(height: 8),
          Card(
            color: colorScheme.surfaceContainerHighest,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Icon(
                    Icons.timer_off_outlined,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      isHost
                          ? 'Time is up — advance to the next question when ready.'
                          : 'Time is up! Waiting for the host to continue.',
                      style: textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        if (isHost) ...[
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: quizState.isActionInProgress
                ? null
                : () async {
                    final wasLast = quizState.isLastQuestion;
                    final ok = await ref
                        .read(quizProvider.notifier)
                        .nextQuestion(
                          roomId: roomId,
                          hostToken: hostToken,
                        );
                    if (ok && wasLast && mounted) {
                      widget.onQuizEnded?.call();
                    }
                  },
            icon: quizState.isActionInProgress
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Icon(
                    quizState.isLastQuestion
                        ? Icons.flag_rounded
                        : Icons.arrow_forward_rounded,
                  ),
            label: Text(
              quizState.isLastQuestion ? 'Finish Quiz' : 'Next Question',
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: quizState.isActionInProgress
                ? null
                : () => _confirmEndQuiz(roomId: roomId, hostToken: hostToken),
            icon: const Icon(Icons.stop_circle_outlined),
            label: const Text('End Quiz'),
          ),
        ],
      ],
    );
  }

  Widget _buildStatusCard({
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
              Icon(icon, size: 42, color: colorScheme.onSurfaceVariant),
              const SizedBox(height: 12),
              Text(
                title,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                message,
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: 16),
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
