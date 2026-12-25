import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/quiz_provider.dart';
import '../../providers/room_provider.dart';

/// Genre selection screen for Person 2's quiz flow.
///
/// Hosts pick and save a genre, question count, and timer duration while the
/// room remains in `waiting` status, then return to the lobby to start the
/// quiz. Players see a read-only waiting view.
class GenreSelectionScreen extends ConsumerStatefulWidget {
  const GenreSelectionScreen({
    super.key,
    required this.roomCode,
    this.onGenreSaved,
    this.onBackToLobby,
  });

  final String roomCode;
  final VoidCallback? onGenreSaved;
  final VoidCallback? onBackToLobby;

  @override
  ConsumerState<GenreSelectionScreen> createState() =>
      _GenreSelectionScreenState();
}

class _GenreSelectionScreenState extends ConsumerState<GenreSelectionScreen> {
  static const _questionCountOptions = [3, 5];
  static const _timerOptions = [10, 15, 20, 30, 45];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final notifier = ref.read(quizProvider.notifier);
      notifier.loadGenres();
      final roomId = ref.read(roomProvider).room?.id;
      if (roomId != null) {
        notifier.syncQuizState(roomId);
      }
    });
  }

  String _formatGenreTitle(String genre) {
    if (genre.isEmpty) return genre;
    return genre[0].toUpperCase() + genre.substring(1);
  }

  IconData _genreIcon(String genre) {
    switch (genre.toLowerCase()) {
      case 'science':
        return Icons.science_rounded;
      case 'technology':
        return Icons.memory_rounded;
      case 'history':
        return Icons.account_balance_rounded;
      default:
        return Icons.quiz_rounded;
    }
  }

  String _genreDescription(String genre) {
    switch (genre.toLowerCase()) {
      case 'science':
        return 'Space, chemistry, biology, and physics essentials.';
      case 'technology':
        return 'Networking, data structures, databases, and Git.';
      case 'history':
        return 'Milestones, ancient wonders, and world trade routes.';
      default:
        return 'Curated multiplayer trivia questions.';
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
        title: Text('Select Genre • $effectiveCode'),
        leading: widget.onBackToLobby == null
            ? null
            : IconButton(
                tooltip: 'Back to Lobby',
                onPressed: widget.onBackToLobby,
                icon: const Icon(Icons.arrow_back_rounded),
              ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: () {
              final notifier = ref.read(quizProvider.notifier);
              notifier.loadGenres();
              if (roomId != null) {
                notifier.syncQuizState(roomId);
              }
            },
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: _buildBody(
              context: context,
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
    required BuildContext context,
    required int? roomId,
    required String hostToken,
    required bool isHost,
    required QuizState quizState,
    required ColorScheme colorScheme,
    required TextTheme textTheme,
  }) {
    if (quizState.isLoadingGenres || quizState.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (roomId == null) {
      return _buildEmptyCard(
        icon: Icons.meeting_room_outlined,
        title: 'Room not loaded',
        message:
            'Join or create a room from the Lobby before selecting a quiz.',
        colorScheme: colorScheme,
        textTheme: textTheme,
      );
    }

    if (quizState.genres.isEmpty) {
      return _buildEmptyCard(
        icon: Icons.category_outlined,
        title: 'No genres available',
        message:
            quizState.errorMessage ??
            'No quiz genres were returned by the server.',
        colorScheme: colorScheme,
        textTheme: textTheme,
        actionLabel: 'Retry',
        onAction: () => ref.read(quizProvider.notifier).loadGenres(),
      );
    }

    final activeQuiz = quizState.quiz;
    final roomStatus = ref.watch(roomProvider).room?.status ?? 'waiting';
    final canEditGenre =
        isHost && roomStatus == 'waiting' && !quizState.isQuizInProgress;
    final selectedGenre = quizState.selectedGenre ?? activeQuiz?.genre;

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
        if (activeQuiz != null) ...[
          Card(
            color: colorScheme.secondaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(
                    Icons.check_circle_outline_rounded,
                    color: colorScheme.onSecondaryContainer,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      activeQuiz.status == 'inProgress'
                          ? 'Quiz in progress: ${_formatGenreTitle(activeQuiz.genre)}'
                          : activeQuiz.status == 'ended'
                          ? 'Quiz ended: ${_formatGenreTitle(activeQuiz.genre)}'
                          : 'Saved: ${_formatGenreTitle(activeQuiz.genre)} • '
                                '${activeQuiz.totalQuestions} questions • '
                                '${activeQuiz.timePerQuestionSeconds}s each',
                      style: textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSecondaryContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
        Text(
          isHost ? 'Choose a genre' : 'Quiz genre',
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          isHost
              ? (canEditGenre
                    ? 'Choose a genre and settings, then return to the lobby to start the quiz.'
                    : 'Quiz genre can only be changed while the room is waiting.')
              : 'Waiting for the host to pick a genre and start the quiz from the lobby.',
          style: textTheme.bodyMedium?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        ...quizState.genres.map((genre) {
          final isSelected = selectedGenre == genre;
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            color: isSelected ? colorScheme.primaryContainer : null,
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: !canEditGenre || quizState.isActionInProgress
                  ? null
                  : () => ref.read(quizProvider.notifier).setDraftGenre(genre),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: isSelected
                          ? colorScheme.primary
                          : colorScheme.surfaceContainerHighest,
                      foregroundColor: isSelected
                          ? colorScheme.onPrimary
                          : colorScheme.onSurfaceVariant,
                      child: Icon(_genreIcon(genre)),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _formatGenreTitle(genre),
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _genreDescription(genre),
                            style: textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (isSelected)
                      Icon(
                        Icons.check_circle_rounded,
                        color: colorScheme.primary,
                      ),
                  ],
                ),
              ),
            ),
          ).animate().fadeIn(duration: 220.ms);
        }),
        if (isHost) ...[
          const SizedBox(height: 16),
          Text(
            'Questions',
            style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: _questionCountOptions.map((count) {
              return ChoiceChip(
                label: Text('$count questions'),
                selected: quizState.questionCount == count,
                onSelected: !canEditGenre || quizState.isActionInProgress
                    ? null
                    : (_) => ref
                          .read(quizProvider.notifier)
                          .setDraftQuestionCount(count),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          Text(
            'Seconds per question',
            style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: _timerOptions.map((seconds) {
              return ChoiceChip(
                label: Text('${seconds}s'),
                selected: quizState.timePerQuestionSeconds == seconds,
                onSelected: !canEditGenre || quizState.isActionInProgress
                    ? null
                    : (_) => ref
                          .read(quizProvider.notifier)
                          .setDraftTimePerQuestion(seconds),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed:
                !canEditGenre ||
                    quizState.isActionInProgress ||
                    selectedGenre == null
                ? null
                : () async {
                    final ok = await ref
                        .read(quizProvider.notifier)
                        .selectGenre(
                          roomId: roomId,
                          hostToken: hostToken,
                          genre: selectedGenre,
                        );
                    if (!ok || !mounted) return;
                    await ref.read(roomProvider.notifier).refreshLobby();
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Genre saved: ${_formatGenreTitle(selectedGenre)}',
                        ),
                      ),
                    );
                    (widget.onGenreSaved ?? widget.onBackToLobby)?.call();
                  },
            icon: quizState.isActionInProgress
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.save_rounded),
            label: const Text('Save Genre & Return to Lobby'),
          ),
          if (widget.onBackToLobby != null) ...[
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: quizState.isActionInProgress
                  ? null
                  : widget.onBackToLobby,
              icon: const Icon(Icons.arrow_back_rounded),
              label: const Text('Cancel'),
            ),
          ],
        ] else ...[
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      activeQuiz != null
                          ? 'Host picked ${_formatGenreTitle(activeQuiz.genre)}. '
                                'Starting soon...'
                          : 'Waiting for the host to save a genre...',
                      style: textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildEmptyCard({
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
                  icon: const Icon(Icons.refresh_rounded),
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
