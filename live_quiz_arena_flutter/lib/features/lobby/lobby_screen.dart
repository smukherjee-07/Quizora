import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/app_router.dart';
import '../../core/app_theme.dart';
import '../../core/quizora_widgets.dart';
import '../../providers/answer_provider.dart';
import '../../providers/quiz_provider.dart';
import '../../providers/room_provider.dart';

class LobbyScreen extends ConsumerStatefulWidget {
  const LobbyScreen({
    super.key,
    required this.roomCode,
  });

  final String roomCode;

  @override
  ConsumerState<LobbyScreen> createState() => _LobbyScreenState();
}

class _LobbyScreenState extends ConsumerState<LobbyScreen> {
  int? _syncedRoomId;
  bool _exitingToHome = false;

  void _ensureQuizSynced(int? roomId) {
    if (roomId == null || _syncedRoomId == roomId) return;
    _syncedRoomId = roomId;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(quizProvider.notifier).syncQuizState(roomId);
    });
  }

  Future<void> _returnHomeAfterEnd() async {
    if (_exitingToHome || !mounted) return;
    _exitingToHome = true;
    await ref.read(quizProvider.notifier).reset();
    ref.read(answerProvider.notifier).reset();
    await ref.read(roomProvider.notifier).cleanupSessionAndStreams();
    if (!mounted) return;
    context.go(AppRoutes.home);
  }

  String _formatGenreTitle(String genre) {
    if (genre.isEmpty) return genre;
    return genre[0].toUpperCase() + genre.substring(1);
  }

  @override
  Widget build(BuildContext context) {
    final roomState = ref.watch(roomProvider);
    final quizState = ref.watch(quizProvider);
    final room = roomState.room;
    final participants = roomState.participants;
    final quizoraColors = context.quizoraColors;
    final textTheme = Theme.of(context).textTheme;

    final effectiveCode = room?.code ?? widget.roomCode.toUpperCase();
    final status = room?.status ?? 'waiting';
    final pendingQuiz = quizState.isQuizPending ? quizState.quiz : null;
    final savedGenre = pendingQuiz?.genre ?? room?.selectedGenre;
    final hasSelectedGenre =
        savedGenre != null &&
        savedGenre.trim().isNotEmpty &&
        pendingQuiz != null;
    final recentlySaved =
        hasSelectedGenre &&
        quizState.lastGenreSavedAt != null &&
        DateTime.now().difference(quizState.lastGenreSavedAt!).inSeconds < 6;
    final isBusy =
        roomState.isLoading ||
        quizState.isActionInProgress ||
        quizState.isSavingGenre ||
        quizState.isStartingQuiz;
    final canStartQuiz =
        status == 'waiting' && hasSelectedGenre && room?.id != null && !isBusy;

    _ensureQuizSynced(room?.id);

    ref.listen<RoomState>(roomProvider, (previous, next) {
      if (next.room?.status == 'ended' &&
          previous?.room?.status != 'ended' &&
          !_exitingToHome) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _returnHomeAfterEnd();
        });
      }
    });

    ref.listen<QuizState>(quizProvider, (previous, next) {
      if (next.isQuizInProgress &&
          !(previous?.isQuizInProgress ?? false) &&
          status != 'ended') {
        if (mounted) {
          context.go('${AppRoutes.question}/$effectiveCode');
        }
      }
      if (next.isQuizEnded &&
          !(previous?.isQuizEnded ?? false) &&
          !_exitingToHome) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _returnHomeAfterEnd();
        });
      }
    });

    final statusBg = status == 'waiting'
        ? AppTheme.selectPeriwinkleTint
        : status == 'inProgress'
        ? quizoraColors.correctContainer
        : quizoraColors.wrongContainer;
    final statusBorder = status == 'waiting'
        ? AppTheme.selectPeriwinkle.withValues(alpha: 0.55)
        : status == 'inProgress'
        ? quizoraColors.correctBorder
        : quizoraColors.wrongBorder;
    final statusFg = status == 'waiting'
        ? AppTheme.selectPeriwinkle
        : status == 'inProgress'
        ? quizoraColors.correct
        : quizoraColors.wrong;

    final roomCard = ArenaSurfaceCard(
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'ROOM CODE',
                      style: TextStyle(
                        color: AppTheme.textMuted,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.3,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            effectiveCode,
                            style: textTheme.headlineMedium?.copyWith(
                              color: AppTheme.textPrimary,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 3.5,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          tooltip: 'Copy Room Code',
                          style: IconButton.styleFrom(
                            backgroundColor: AppTheme.arenaCardSubtle,
                            side: const BorderSide(color: AppTheme.arenaBorder),
                          ),
                          onPressed: () {
                            Clipboard.setData(
                              ClipboardData(text: effectiveCode),
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Room code copied!'),
                              ),
                            );
                          },
                          icon: const Icon(Icons.copy_rounded, size: 18),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: statusBg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: statusBorder),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.circle, size: 6.5, color: statusFg),
                    const SizedBox(width: 6),
                    Text(
                      status.toUpperCase(),
                      style: TextStyle(
                        color: statusFg,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            decoration: BoxDecoration(
              color: AppTheme.arenaCardSubtle,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppTheme.arenaBorder),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.28),
                        blurRadius: 18,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: QrImageView(
                    data: effectiveCode,
                    version: QrVersions.auto,
                    size: 168,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Scan with phone or share the 6-character code to join',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppTheme.textMuted,
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 260.ms);

    final genreCard = ArenaSurfaceCard(
      padding: EdgeInsets.zero,
      borderColor: recentlySaved
          ? quizoraColors.correct.withValues(alpha: 0.7)
          : hasSelectedGenre
          ? AppTheme.selectPeriwinkle.withValues(alpha: 0.45)
          : null,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(19),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Accent strip
              Container(
                width: 4,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: recentlySaved
                        ? [quizoraColors.correct, AppTheme.selectPeriwinkle]
                        : hasSelectedGenre
                        ? const [AppTheme.coralStart, AppTheme.selectPeriwinkle]
                        : [AppTheme.arenaBorder, AppTheme.arenaBorder],
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 16,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: hasSelectedGenre
                              ? AppTheme.selectPeriwinkleTint
                              : AppTheme.arenaCardSubtle,
                          borderRadius: BorderRadius.circular(11),
                          border: Border.all(
                            color: hasSelectedGenre
                                ? AppTheme.selectPeriwinkle.withValues(
                                    alpha: 0.5,
                                  )
                                : AppTheme.arenaBorder,
                          ),
                        ),
                        child: Icon(
                          hasSelectedGenre
                              ? Icons.auto_awesome_rounded
                              : Icons.category_outlined,
                          color: hasSelectedGenre
                              ? AppTheme.selectPeriwinkle
                              : AppTheme.textMuted,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Row(
                              children: [
                                Text(
                                  hasSelectedGenre
                                      ? 'ACTIVE GENRE'
                                      : 'GENRE REQUIRED',
                                  style: TextStyle(
                                    color: hasSelectedGenre
                                        ? AppTheme.selectPeriwinkle
                                        : AppTheme.textMuted,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1.0,
                                  ),
                                ),
                                if (recentlySaved) ...[
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: quizoraColors.correctContainer,
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(
                                        color: quizoraColors.correctBorder,
                                      ),
                                    ),
                                    child: Text(
                                      'SAVED',
                                      style: TextStyle(
                                        color: quizoraColors.correct,
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.6,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(
                              hasSelectedGenre
                                  ? _formatGenreTitle(savedGenre)
                                  : 'No quiz genre selected',
                              style: const TextStyle(
                                color: AppTheme.textPrimary,
                                fontWeight: FontWeight.w700,
                                fontSize: 15.5,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              hasSelectedGenre
                                  ? '${pendingQuiz.totalQuestions} questions • '
                                        '${pendingQuiz.timePerQuestionSeconds}s each'
                                  : (roomState.isHost
                                        ? 'Choose a preset or custom topic to unlock Start.'
                                        : 'Waiting for the host to pick a quiz genre.'),
                              style: const TextStyle(
                                color: AppTheme.textMuted,
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (roomState.isHost && status == 'waiting') ...[
                        const SizedBox(width: 8),
                        TextButton.icon(
                          onPressed: isBusy
                              ? null
                              : () => context.go(
                                  '${AppRoutes.genre}/$effectiveCode',
                                ),
                          style: TextButton.styleFrom(
                            foregroundColor: AppTheme.peachTint,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            backgroundColor: AppTheme.arenaCardSubtle,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                              side: const BorderSide(
                                color: AppTheme.arenaBorder,
                              ),
                            ),
                          ),
                          icon: const Icon(Icons.edit_rounded, size: 15),
                          label: Text(
                            hasSelectedGenre ? 'Change' : 'Select',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(delay: 60.ms, duration: 260.ms);

    final participantsCard = ArenaSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.groups_rounded,
                size: 19,
                color: AppTheme.selectPeriwinkle,
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Participants',
                  style: TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              ArenaPill(
                label: '${participants.length} joined',
                backgroundColor: AppTheme.arenaCardSubtle,
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (participants.isEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.arenaCardSubtle,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppTheme.arenaBorder),
              ),
              child: const Text(
                'Waiting for players to join...',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppTheme.textMuted, fontSize: 13.5),
              ),
            )
          else
            ...participants.map(
              (p) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.arenaCardSubtle,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppTheme.arenaBorder),
                ),
                child: Row(
                  children: [
                    // Avatar ring
                    Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: p.isHost
                            ? AppTheme.primaryGradient
                            : LinearGradient(
                                colors: [
                                  AppTheme.selectPeriwinkle.withValues(
                                    alpha: 0.85,
                                  ),
                                  AppTheme.selectPeriwinkle.withValues(
                                    alpha: 0.35,
                                  ),
                                ],
                              ),
                      ),
                      child: CircleAvatar(
                        radius: 17,
                        backgroundColor: AppTheme.arenaCard,
                        foregroundColor: AppTheme.textPrimary,
                        child: Text(
                          p.displayName.isNotEmpty
                              ? p.displayName[0].toUpperCase()
                              : '?',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p.displayName,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppTheme.textPrimary,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              Icon(
                                Icons.circle,
                                size: 6.5,
                                color: p.isConnected
                                    ? AppTheme.liveDot
                                    : AppTheme.textMuted,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                p.isConnected ? 'Connected' : 'Disconnected',
                                style: TextStyle(
                                  color: p.isConnected
                                      ? quizoraColors.correct
                                      : AppTheme.textMuted,
                                  fontSize: 11.5,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (p.isHost)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.coralStart.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppTheme.coralStart.withValues(alpha: 0.45),
                          ),
                        ),
                        child: const Text(
                          'HOST',
                          style: TextStyle(
                            color: AppTheme.peachTint,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                  ],
                ),
              ).animate().fadeIn(duration: 240.ms),
            ),
        ],
      ),
    ).animate().fadeIn(delay: 110.ms, duration: 260.ms);

    final actionDock = roomState.isHost
        ? ArenaSurfaceCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CoralGradientButton(
                  label: quizState.isStartingQuiz
                      ? 'Starting Quiz...'
                      : 'Start Quiz Room',
                  icon: Icons.play_arrow_rounded,
                  isLoading: quizState.isStartingQuiz,
                  onPressed: !canStartQuiz
                      ? null
                      : () async {
                          final started = await ref
                              .read(quizProvider.notifier)
                              .startQuiz(
                                roomId: room!.id!,
                                hostToken: roomState.hostToken ?? '',
                              );
                          if (!started || !mounted) return;
                          await ref.read(roomProvider.notifier).refreshLobby();
                          if (context.mounted) {
                            context.go('${AppRoutes.question}/$effectiveCode');
                          }
                        },
                ),
                if (status == 'waiting' && !hasSelectedGenre) ...[
                  const SizedBox(height: 8),
                  const Text(
                    'Select a quiz genre first to enable Start Quiz Room.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppTheme.textMuted,
                      fontSize: 12,
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: isBusy || status != 'waiting'
                            ? null
                            : () => context.go(
                                '${AppRoutes.genre}/$effectiveCode',
                              ),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 44),
                        ),
                        icon: const Icon(Icons.category_rounded, size: 17),
                        label: const Text('Select Quiz Genre'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    TextButton.icon(
                      onPressed: isBusy || status == 'ended'
                          ? null
                          : () => ref.read(roomProvider.notifier).endRoom(),
                      style: TextButton.styleFrom(
                        minimumSize: const Size(0, 44),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        foregroundColor: const Color(0xFFFCA5A5),
                        backgroundColor: quizoraColors.wrongContainer
                            .withValues(alpha: 0.65),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(
                            color: quizoraColors.wrongBorder.withValues(
                              alpha: 0.6,
                            ),
                          ),
                        ),
                      ),
                      icon: const Icon(Icons.stop_circle_outlined, size: 17),
                      label: const Text('End Room'),
                    ),
                  ],
                ),
              ],
            ),
          )
        : null;

    return Scaffold(
      backgroundColor: AppTheme.arenaCanvas,
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back to Home',
          onPressed: () => context.go(AppRoutes.home),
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
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: ArenaPill(
              label: '${participants.length}',
              leading: const Icon(
                Icons.groups_rounded,
                size: 15,
                color: AppTheme.textMuted,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Refresh Lobby',
            onPressed: () {
              ref.read(roomProvider.notifier).refreshLobby();
              if (room?.id != null) {
                ref.read(quizProvider.notifier).syncQuizState(room!.id!);
              }
            },
            icon: const Icon(Icons.refresh_rounded, color: AppTheme.textMuted),
          ),
          IconButton(
            tooltip: 'Leave Room',
            onPressed: () async {
              await ref.read(quizProvider.notifier).reset();
              ref.read(answerProvider.notifier).reset();
              await ref.read(roomProvider.notifier).leaveRoom();
              if (context.mounted) {
                context.go(AppRoutes.home);
              }
            },
            icon: const Icon(
              Icons.exit_to_app_rounded,
              color: AppTheme.textMuted,
            ),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: ArenaAmbientBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1080),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (roomState.errorMessage != null) ...[
                      _ErrorBanner(
                        message: roomState.errorMessage!,
                        colors: quizoraColors,
                      ),
                      const SizedBox(height: 14),
                    ],
                    if (quizState.errorMessage != null) ...[
                      _ErrorBanner(
                        message: quizState.errorMessage!,
                        colors: quizoraColors,
                      ),
                      const SizedBox(height: 14),
                    ],
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final wide = constraints.maxWidth >= 900;
                        if (!wide) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              roomCard,
                              const SizedBox(height: 16),
                              genreCard,
                              const SizedBox(height: 16),
                              participantsCard,
                              if (actionDock != null) ...[
                                const SizedBox(height: 16),
                                actionDock,
                              ],
                            ],
                          );
                        }

                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 5,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  roomCard,
                                  if (actionDock != null) ...[
                                    const SizedBox(height: 16),
                                    actionDock,
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(width: 20),
                            Expanded(
                              flex: 6,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  genreCard,
                                  const SizedBox(height: 16),
                                  participantsCard,
                                ],
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message, required this.colors});

  final String message;
  final QuizoraColors colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.wrongContainer,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.wrongBorder),
      ),
      child: Text(
        message,
        style: TextStyle(color: colors.wrong, fontSize: 13),
      ),
    );
  }
}
