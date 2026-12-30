import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_theme.dart';
import '../../core/quizora_widgets.dart';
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
  bool _isSubmittingSave = false;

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
    final textTheme = Theme.of(context).textTheme;
    final effectiveCode = room?.code ?? widget.roomCode.toUpperCase();

    if (quizState.genres.isNotEmpty) {
      _syncControllersOnce(quizState);
    }

    final activeQuiz = quizState.quiz;
    final roomStatus = room?.status ?? 'waiting';
    final canEditGenre =
        isHost && roomStatus == 'waiting' && !quizState.isQuizInProgress;
    final isBusy =
        _isSubmittingSave ||
        quizState.isActionInProgress ||
        quizState.isSavingGenre;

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

    final showActionBar =
        isHost &&
        roomId != null &&
        !quizState.isLoadingGenres &&
        !quizState.isLoading;

    return Scaffold(
      backgroundColor: AppTheme.arenaCanvas,
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back to Home',
          onPressed: widget.onBackToHome ?? widget.onBackToLobby,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              const QuizoraLogoMark(title: 'Quizora Arena'),
              const SizedBox(width: 12),
              ArenaPill(
                label: '#Room $effectiveCode',
                leading: const Icon(
                  Icons.circle,
                  size: 8,
                  color: AppTheme.liveDot,
                ),
              ),
            ],
          ),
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
            icon: const Icon(Icons.refresh_rounded, color: AppTheme.textMuted),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: ArenaAmbientBackground(
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 760),
                    child: _buildScrollBody(
                      context: context,
                      roomId: roomId,
                      isHost: isHost,
                      canEditGenre: canEditGenre,
                      isBusy: isBusy,
                      customText: customText,
                      customError: customError,
                      quizState: quizState,
                      textTheme: textTheme,
                    ),
                  ),
                ),
              ),
              if (showActionBar)
                _buildStickyActionBar(
                  context: context,
                  roomId: roomId,
                  hostToken: hostToken,
                  effectiveGenre: effectiveGenre,
                  canSave: canSave,
                  isBusy: isBusy,
                  isSaving: _isSubmittingSave || quizState.isSavingGenre,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildScrollBody({
    required BuildContext context,
    required int? roomId,
    required bool isHost,
    required bool canEditGenre,
    required bool isBusy,
    required String customText,
    required String? customError,
    required QuizState quizState,
    required TextTheme textTheme,
  }) {
    if (quizState.isLoadingGenres || quizState.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppTheme.selectPeriwinkle),
      );
    }

    if (roomId == null) {
      return _buildEmptyCard(
        icon: Icons.meeting_room_outlined,
        title: 'Room not loaded',
        message:
            'Join or create a room from the Home screen before selecting a quiz.',
        textTheme: textTheme,
        actionLabel: widget.onBackToHome != null ? 'Back to Home' : null,
        onAction: widget.onBackToHome,
      );
    }

    final quizoraColors = context.quizoraColors;
    final activeQuiz = quizState.quiz;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
      children: [
        if (quizState.errorMessage != null) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: quizoraColors.wrongContainer,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: quizoraColors.wrongBorder),
            ),
            child: Row(
              children: [
                Icon(Icons.error_outline_rounded, color: quizoraColors.wrong),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    quizState.errorMessage!,
                    style: TextStyle(color: quizoraColors.wrong, fontSize: 13),
                  ),
                ),
                IconButton(
                  tooltip: 'Dismiss',
                  onPressed: () => ref.read(quizProvider.notifier).clearError(),
                  icon: Icon(Icons.close_rounded, color: quizoraColors.wrong),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        if (activeQuiz != null) ...[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.selectPeriwinkleTint,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: AppTheme.selectPeriwinkle.withValues(alpha: 0.55),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.check_circle_outline_rounded,
                  color: AppTheme.selectPeriwinkle,
                  size: 20,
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
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: 13.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
        ],

        // Heading
        Text(
          isHost ? 'Configure Quiz' : 'Quiz Genre',
          style: textTheme.headlineSmall?.copyWith(
            color: AppTheme.textPrimary,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          isHost
              ? (canEditGenre
                    ? 'Choose a topic and match rules, then save and return to the lobby to start.'
                    : 'Quiz genre can only be changed while the room is waiting.')
              : 'Waiting for the host to pick a genre and start the quiz from the lobby.',
          style: const TextStyle(color: AppTheme.textMuted, fontSize: 13.5),
        ),
        const SizedBox(height: 20),

        // Card 1: Topic & AI
        ArenaSurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _CardSectionHeader(
                icon: Icons.auto_awesome_rounded,
                iconColor: AppTheme.peachTint,
                title: 'Topic & AI',
                badge: 'GEMINI READY',
              ),
              const SizedBox(height: 16),
              if (quizState.genres.isNotEmpty) ...[
                const _FieldLabel('Preset genres'),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: quizState.genres.map((genre) {
                    final isSelected =
                        customText.isEmpty &&
                        (quizState.selectedGenre?.toLowerCase() ==
                            genre.toLowerCase());
                    return _SelectablePillChip(
                      label: _formatGenreTitle(genre),
                      icon: _genreIcon(genre),
                      selected: isSelected,
                      enabled: canEditGenre && !isBusy,
                      onTap: () {
                        setState(() => _customGenreController.clear());
                        ref.read(quizProvider.notifier).setDraftGenre(genre);
                      },
                    );
                  }).toList(),
                ).animate().fadeIn(duration: 200.ms),
              ],
              if (isHost) ...[
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.arenaCardSubtle,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppTheme.arenaBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const _FieldLabel('Custom genre or topic'),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _customGenreController,
                        enabled: canEditGenre && !isBusy,
                        maxLength: 60,
                        decoration: InputDecoration(
                          fillColor: AppTheme.arenaCanvas,
                          hintText:
                              'e.g. Dart Async, Indian History, System Design',
                          prefixIcon: const Icon(
                            Icons.edit_note_rounded,
                            color: AppTheme.peachTint,
                            size: 20,
                          ),
                          errorText: customError,
                          suffixIcon: customText.isEmpty
                              ? null
                              : IconButton(
                                  tooltip: 'Clear custom topic',
                                  onPressed: isBusy
                                      ? null
                                      : () => setState(
                                          () => _customGenreController.clear(),
                                        ),
                                  icon: const Icon(Icons.close_rounded),
                                ),
                        ),
                        onChanged: (value) {
                          setState(() {});
                          final trimmed = value.trim();
                          if (trimmed.isNotEmpty) {
                            ref
                                .read(quizProvider.notifier)
                                .setDraftGenre(trimmed);
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      const _FieldLabel('Focus notes for AI (optional)'),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _contextController,
                        enabled: canEditGenre && !isBusy,
                        minLines: 2,
                        maxLines: 3,
                        maxLength: 300,
                        decoration: const InputDecoration(
                          fillColor: AppTheme.arenaCanvas,
                          hintText:
                              'e.g. Include code output questions, focus on Riverpod & REST APIs...',
                          prefixIcon: Icon(
                            Icons.notes_rounded,
                            color: AppTheme.textMuted,
                            size: 20,
                          ),
                        ),
                        onChanged: (value) {
                          ref
                              .read(quizProvider.notifier)
                              .setDraftCustomContext(value);
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ).animate().fadeIn(duration: 240.ms),

        const SizedBox(height: 16),

        if (isHost)
          // Card 2: Match Rules
          ArenaSurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _CardSectionHeader(
                  icon: Icons.tune_rounded,
                  iconColor: AppTheme.selectPeriwinkle,
                  title: 'Match Rules',
                  badge: 'PER PLAYER',
                ),
                const SizedBox(height: 18),
                const _FieldLabel('Difficulty'),
                const SizedBox(height: 8),
                _SegmentedPillGroup<String>(
                  items: _difficultyOptions,
                  selected: quizState.difficulty,
                  enabled: canEditGenre && !isBusy,
                  labelBuilder: _formatGenreTitle,
                  onSelected: (diff) =>
                      ref.read(quizProvider.notifier).setDraftDifficulty(diff),
                ),
                const SizedBox(height: 18),
                const _FieldLabel('Questions'),
                const SizedBox(height: 8),
                _SegmentedPillGroup<int>(
                  items: _questionCountOptions,
                  selected: quizState.questionCount,
                  enabled: canEditGenre && !isBusy,
                  labelBuilder: (count) => '$count Qs',
                  onSelected: (count) => ref
                      .read(quizProvider.notifier)
                      .setDraftQuestionCount(count),
                ),
                const SizedBox(height: 18),
                const _FieldLabel('Seconds per question'),
                const SizedBox(height: 8),
                _SegmentedPillGroup<int>(
                  items: _timerOptions,
                  selected: quizState.timePerQuestionSeconds,
                  enabled: canEditGenre && !isBusy,
                  labelBuilder: (sec) => '${sec}s',
                  onSelected: (sec) => ref
                      .read(quizProvider.notifier)
                      .setDraftTimePerQuestion(sec),
                ),
              ],
            ),
          ).animate().fadeIn(delay: 70.ms, duration: 240.ms)
        else
          ArenaSurfaceCard(
            child: Row(
              children: [
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppTheme.selectPeriwinkle,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    activeQuiz != null
                        ? 'Host picked ${_formatGenreTitle(activeQuiz.genre)}. '
                              'Starting soon from the lobby...'
                        : 'Waiting for the host to save a genre...',
                    style: const TextStyle(
                      color: AppTheme.textMuted,
                      fontSize: 13.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildStickyActionBar({
    required BuildContext context,
    required int roomId,
    required String hostToken,
    required String effectiveGenre,
    required bool canSave,
    required bool isBusy,
    required bool isSaving,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: AppTheme.arenaCard.withValues(alpha: 0.96),
        border: Border(
          top: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.28),
            blurRadius: 18,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 520;
              final primaryBtn = CoralGradientButton(
                label: isSaving
                    ? 'Generating & Saving...'
                    : 'Save Genre & Return to Lobby',
                icon: Icons.save_rounded,
                isLoading: isSaving,
                onPressed: !canSave
                    ? null
                    : () async {
                        if (_isSubmittingSave) return;
                        setState(() => _isSubmittingSave = true);
                        try {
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
                          (widget.onGenreSaved ?? widget.onBackToLobby)?.call();
                        } finally {
                          if (mounted) {
                            setState(() => _isSubmittingSave = false);
                          }
                        }
                      },
              );

              final statusBanner = !isSaving
                  ? null
                  : const Padding(
                      padding: EdgeInsets.only(bottom: 10),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          LinearProgressIndicator(
                            color: AppTheme.selectPeriwinkle,
                            backgroundColor: AppTheme.arenaCardSubtle,
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Generating questions with Gemini AI... Please wait (up to 45s).',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppTheme.textMuted,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    );

              final backBtn = widget.onBackToLobby == null
                  ? null
                  : OutlinedButton.icon(
                      onPressed: isBusy ? null : widget.onBackToLobby,
                      style: OutlinedButton.styleFrom(
                        minimumSize: Size(compact ? double.infinity : 156, 48),
                      ),
                      icon: const Icon(Icons.meeting_room_outlined, size: 18),
                      label: const Text('Back to Lobby'),
                    );

              if (backBtn == null) {
                return statusBanner == null
                    ? primaryBtn
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [statusBanner, primaryBtn],
                      );
              }
              if (compact) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ?statusBanner,
                    primaryBtn,
                    const SizedBox(height: 8),
                    backBtn,
                  ],
                );
              }
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ?statusBanner,
                  Row(
                    children: [
                      backBtn,
                      const SizedBox(width: 12),
                      Expanded(child: primaryBtn),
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

  Widget _buildEmptyCard({
    required IconData icon,
    required String title,
    required String message,
    required TextTheme textTheme,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ArenaSurfaceCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 42, color: AppTheme.textMuted),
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
                style: const TextStyle(color: AppTheme.textMuted),
              ),
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: 18),
                CoralGradientButton(
                  label: actionLabel,
                  icon: Icons.arrow_back_rounded,
                  expanded: false,
                  onPressed: onAction,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _CardSectionHeader extends StatelessWidget {
  const _CardSectionHeader({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.badge,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String badge;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: AppTheme.arenaCardSubtle,
            borderRadius: BorderRadius.circular(9),
            border: Border.all(color: AppTheme.arenaBorder),
          ),
          child: Icon(icon, size: 17, color: iconColor),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
          decoration: BoxDecoration(
            color: AppTheme.arenaCardSubtle,
            borderRadius: BorderRadius.circular(7),
            border: Border.all(color: AppTheme.arenaBorder),
          ),
          child: Text(
            badge,
            style: const TextStyle(
              color: AppTheme.textMuted,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.7,
            ),
          ),
        ),
      ],
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: AppTheme.textMuted,
        fontSize: 12.5,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
      ),
    );
  }
}

class _SelectablePillChip extends StatelessWidget {
  const _SelectablePillChip({
    required this.label,
    required this.selected,
    required this.enabled,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final bg = selected
        ? AppTheme.selectPeriwinkleTint
        : AppTheme.arenaCardSubtle;
    final border = selected ? AppTheme.selectPeriwinkle : AppTheme.arenaBorder;
    final fg = selected ? AppTheme.textPrimary : AppTheme.textMuted;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: border, width: selected ? 1.5 : 1),
        boxShadow: selected
            ? [
                BoxShadow(
                  color: AppTheme.selectPeriwinkle.withValues(alpha: 0.24),
                  blurRadius: 12,
                ),
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(11),
          onTap: enabled ? onTap : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(
                    icon,
                    size: 16,
                    color: selected ? AppTheme.selectPeriwinkle : fg,
                  ),
                  const SizedBox(width: 7),
                ],
                Text(
                  label,
                  style: TextStyle(
                    color: fg,
                    fontSize: 13.5,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SegmentedPillGroup<T> extends StatelessWidget {
  const _SegmentedPillGroup({
    required this.items,
    required this.selected,
    required this.enabled,
    required this.labelBuilder,
    required this.onSelected,
  });

  final List<T> items;
  final T selected;
  final bool enabled;
  final String Function(T) labelBuilder;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppTheme.arenaCardSubtle,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.arenaBorder),
      ),
      child: Row(
        children: items.map((item) {
          final isSelected = item == selected;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppTheme.selectPeriwinkleTint
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(
                    color: isSelected
                        ? AppTheme.selectPeriwinkle.withValues(alpha: 0.75)
                        : Colors.transparent,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: AppTheme.selectPeriwinkle.withValues(
                              alpha: 0.20,
                            ),
                            blurRadius: 8,
                          ),
                        ]
                      : null,
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(9),
                    onTap: enabled ? () => onSelected(item) : null,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 10,
                        horizontal: 6,
                      ),
                      child: Text(
                        labelBuilder(item),
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: isSelected
                              ? AppTheme.textPrimary
                              : AppTheme.textMuted,
                          fontSize: 13,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
