import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_theme.dart';
import '../../providers/quiz_provider.dart';
import '../../providers/room_provider.dart';

/// Genre selection screen supporting preset genres, custom topics (2-60 chars),
/// difficulty, and optional Gemini focus notes.
///
/// Hosts save settings while the room remains in `waiting` status and return
/// to the lobby to start the quiz. The AppBar back button returns to Home
/// without leaving the room.
class GenreSelectionScreen extends ConsumerStatefulWidget {
  const GenreSelectionScreen({
    super.key,
    required this.roomCode,
    this.onGenreSaved,
    this.onBackToLobby,
    this.onBackToHome,
  });

  final String roomCode;
  final VoidCallback? onGenreSaved;
  final VoidCallback? onBackToLobby;
  final VoidCallback? onBackToHome;

  @override
  ConsumerState<GenreSelectionScreen> createState() =>
      _GenreSelectionScreenState();
}

class _GenreSelectionScreenState extends ConsumerState<GenreSelectionScreen> {
  static const _questionCountOptions = [3, 5, 8, 10];
  static const _timerOptions = [10, 15, 20, 30, 45];
  static const _difficultyOptions = ['easy', 'medium', 'hard'];

  final _customGenreController = TextEditingController();
  final _contextController = TextEditingController();
  bool _controllersInitialized = false;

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

  @override
  void dispose() {
    _customGenreController.dispose();
    _contextController.dispose();
    super.dispose();
  }

  void _syncControllersOnce(QuizState quizState) {
    if (_controllersInitialized) return;
    _controllersInitialized = true;

    final currentGenre = quizState.selectedGenre ?? quizState.quiz?.genre ?? '';
    final isPreset = quizState.genres.any(
      (g) => g.toLowerCase() == currentGenre.toLowerCase(),
    );
    if (currentGenre.isNotEmpty && !isPreset) {
      _customGenreController.text = currentGenre;
    }
    if (quizState.customContext.isNotEmpty) {
      _contextController.text = quizState.customContext;
    }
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
        return Icons.auto_awesome_rounded;
    }
  }

  String? _validateGenre(String raw) {
    final trimmed = raw.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (trimmed.isEmpty) return null;
    if (trimmed.length < 2 || trimmed.length > 60) {
      return 'Custom genre must be 2 to 60 characters';
    }
    return null;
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

    if (quizState.genres.isNotEmpty) {
      _syncControllersOnce(quizState);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Select Genre • $effectiveCode'),
        leading: IconButton(
          tooltip: 'Back to Home',
          onPressed: widget.onBackToHome ?? widget.onBackToLobby,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: quizState.isSavingGenre
                ? null
                : () {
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
            'Join or create a room from the Home screen before selecting a quiz.',
        colorScheme: colorScheme,
        textTheme: textTheme,
        actionLabel: widget.onBackToHome != null ? 'Back to Home' : null,
        onAction: widget.onBackToHome,
      );
    }

    final quizoraColors = context.quizoraColors;
    final activeQuiz = quizState.quiz;
    final roomStatus = ref.watch(roomProvider).room?.status ?? 'waiting';
    final canEditGenre =
        isHost && roomStatus == 'waiting' && !quizState.isQuizInProgress;
    final isBusy = quizState.isActionInProgress || quizState.isSavingGenre;

    final customText = _customGenreController.text.trim();
    final customError = _validateGenre(customText);
    final effectiveGenre = customText.isNotEmpty
        ? customText.replaceAll(RegExp(r'\s+'), ' ')
        : (quizState.selectedGenre ?? activeQuiz?.genre ?? '');
    final canSave =
        canEditGenre &&
        !isBusy &&
        customError == null &&
        effectiveGenre.length >= 2 &&
        effectiveGenre.length <= 60;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        if (quizState.errorMessage != null) ...[
          Card(
            color: quizoraColors.wrongContainer,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Icon(
                    Icons.error_outline_rounded,
                    color: quizoraColors.wrong,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      quizState.errorMessage!,
                      style: TextStyle(color: quizoraColors.wrong),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Dismiss',
                    onPressed: () =>
                        ref.read(quizProvider.notifier).clearError(),
                    icon: Icon(
                      Icons.close_rounded,
                      color: quizoraColors.wrong,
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
              padding: const EdgeInsets.all(14),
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
          isHost ? 'Choose or create a genre' : 'Quiz genre',
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          isHost
              ? (canEditGenre
                    ? 'Pick a preset or enter any custom topic, then return to the lobby to start the quiz.'
                    : 'Quiz genre can only be changed while the room is waiting.')
              : 'Waiting for the host to pick a genre and start the quiz from the lobby.',
          style: textTheme.bodyMedium?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        if (quizState.genres.isNotEmpty) ...[
          Text(
            'Preset genres',
            style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: quizState.genres.map((genre) {
              final isSelected =
                  customText.isEmpty &&
                  (quizState.selectedGenre?.toLowerCase() ==
                      genre.toLowerCase());
              return ChoiceChip(
                avatar: Icon(
                  _genreIcon(genre),
                  size: 18,
                  color: isSelected
                      ? colorScheme.onPrimaryContainer
                      : colorScheme.onSurfaceVariant,
                ),
                label: Text(_formatGenreTitle(genre)),
                selected: isSelected,
                selectedColor: colorScheme.primaryContainer,
                onSelected: !canEditGenre || isBusy
                    ? null
                    : (_) {
                        setState(() {
                          _customGenreController.clear();
                        });
                        ref.read(quizProvider.notifier).setDraftGenre(genre);
                      },
              );
            }).toList(),
          ).animate().fadeIn(duration: 200.ms),
          const SizedBox(height: 18),
        ],
        if (isHost) ...[
          Text(
            'Custom genre or topic',
            style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _customGenreController,
            enabled: canEditGenre && !isBusy,
            maxLength: 60,
            decoration: InputDecoration(
              hintText: 'e.g. Dart Async, Indian History, System Design',
              prefixIcon: const Icon(Icons.auto_awesome_rounded),
              errorText: customError,
              suffixIcon: customText.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear custom topic',
                      onPressed: isBusy
                          ? null
                          : () {
                              setState(() {
                                _customGenreController.clear();
                              });
                            },
                      icon: const Icon(Icons.close_rounded),
                    ),
            ),
            onChanged: (value) {
              setState(() {});
              final trimmed = value.trim();
              if (trimmed.isNotEmpty) {
                ref.read(quizProvider.notifier).setDraftGenre(trimmed);
              }
            },
          ),
          const SizedBox(height: 12),
          Text(
            'Focus notes for AI (optional)',
            style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _contextController,
            enabled: canEditGenre && !isBusy,
            minLines: 2,
            maxLines: 3,
            maxLength: 300,
            decoration: const InputDecoration(
              hintText:
                  'e.g. Include code output questions, focus on Riverpod & REST APIs...',
              prefixIcon: Icon(Icons.notes_rounded),
            ),
            onChanged: (value) {
              ref.read(quizProvider.notifier).setDraftCustomContext(value);
            },
          ),
          const SizedBox(height: 14),
          Text(
            'Difficulty',
            style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: _difficultyOptions.map((diff) {
              final selected = quizState.difficulty == diff;
              return ChoiceChip(
                label: Text(_formatGenreTitle(diff)),
                selected: selected,
                selectedColor: colorScheme.primaryContainer,
                onSelected: !canEditGenre || isBusy
                    ? null
                    : (_) => ref
                          .read(quizProvider.notifier)
                          .setDraftDifficulty(diff),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          Text(
            'Questions',
            style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _questionCountOptions.map((count) {
              return ChoiceChip(
                label: Text('$count questions'),
                selected: quizState.questionCount == count,
                selectedColor: colorScheme.primaryContainer,
                onSelected: !canEditGenre || isBusy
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
            runSpacing: 8,
            children: _timerOptions.map((seconds) {
              return ChoiceChip(
                label: Text('${seconds}s'),
                selected: quizState.timePerQuestionSeconds == seconds,
                selectedColor: colorScheme.primaryContainer,
                onSelected: !canEditGenre || isBusy
                    ? null
                    : (_) => ref
                          .read(quizProvider.notifier)
                          .setDraftTimePerQuestion(seconds),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: !canSave
                ? null
                : () async {
                    final ok = await ref
                        .read(quizProvider.notifier)
                        .selectGenre(
                          roomId: roomId,
                          hostToken: hostToken,
                          genre: effectiveGenre,
                          customContext: _contextController.text,
                        );
                    if (!ok || !mounted) return;
                    await ref.read(roomProvider.notifier).refreshLobby();
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Genre saved: ${_formatGenreTitle(effectiveGenre)}',
                        ),
                      ),
                    );
                    (widget.onGenreSaved ?? widget.onBackToLobby)?.call();
                  },
            icon: quizState.isSavingGenre
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.save_rounded),
            label: Text(
              quizState.isSavingGenre
                  ? 'Generating & Saving...'
                  : 'Save Genre & Return to Lobby',
            ),
          ),
          if (widget.onBackToLobby != null) ...[
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: isBusy ? null : widget.onBackToLobby,
              icon: const Icon(Icons.meeting_room_outlined),
              label: const Text('Back to Lobby'),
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
                                'Starting soon from the lobby...'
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
                  icon: const Icon(Icons.arrow_back_rounded),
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
