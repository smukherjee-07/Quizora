import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/app_router.dart';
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

  void _ensureQuizSynced(int? roomId) {
    if (roomId == null || _syncedRoomId == roomId) return;
    _syncedRoomId = roomId;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(quizProvider.notifier).syncQuizState(roomId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final roomState = ref.watch(roomProvider);
    final quizState = ref.watch(quizProvider);
    final room = roomState.room;
    final participants = roomState.participants;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final effectiveCode = room?.code ?? widget.roomCode.toUpperCase();
    final status = room?.status ?? 'waiting';

    _ensureQuizSynced(room?.id);

    ref.listen<QuizState>(quizProvider, (previous, next) {
      if (next.isQuizInProgress && !(previous?.isQuizInProgress ?? false)) {
        if (mounted) {
          context.go('${AppRoutes.question}/$effectiveCode');
        }
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Text('Lobby • $effectiveCode'),
        actions: [
          IconButton(
            tooltip: 'Refresh Lobby',
            onPressed: () => ref.read(roomProvider.notifier).refreshLobby(),
            icon: const Icon(Icons.refresh_rounded),
          ),
          IconButton(
            tooltip: 'Leave Room',
            onPressed: () async {
              await ref.read(roomProvider.notifier).leaveRoom();
              if (context.mounted) {
                context.go(AppRoutes.home);
              }
            },
            icon: const Icon(Icons.exit_to_app_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'ROOM CODE',
                                  style: textTheme.labelMedium?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Text(
                                      effectiveCode,
                                      style: textTheme.headlineMedium?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 3,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    IconButton(
                                      tooltip: 'Copy Room Code',
                                      onPressed: () {
                                        Clipboard.setData(
                                          ClipboardData(text: effectiveCode),
                                        );
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text('Room code copied!'),
                                          ),
                                        );
                                      },
                                      icon: const Icon(Icons.copy_rounded),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            Chip(
                              label: Text(status.toUpperCase()),
                              backgroundColor: status == 'waiting'
                                  ? colorScheme.primaryContainer
                                  : status == 'inProgress'
                                  ? colorScheme.tertiaryContainer
                                  : colorScheme.errorContainer,
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: QrImageView(
                            data: effectiveCode,
                            version: QrVersions.auto,
                            size: 160,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Share this code or QR with players to join',
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (roomState.errorMessage != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    roomState.errorMessage!,
                    style: TextStyle(color: colorScheme.error),
                  ),
                ],
                const SizedBox(height: 20),
                Text(
                  'Participants (${participants.length})',
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                if (participants.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Text('Waiting for players to join...'),
                    ),
                  )
                else
                  ...participants.map(
                    (p) => Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          child: Text(
                            p.displayName.isNotEmpty
                                ? p.displayName[0].toUpperCase()
                                : '?',
                          ),
                        ),
                        title: Text(p.displayName),
                        subtitle: Text(
                          p.isConnected ? 'Connected' : 'Disconnected',
                        ),
                        trailing: p.isHost
                            ? Chip(
                                label: const Text('HOST'),
                                backgroundColor: colorScheme.secondaryContainer,
                              )
                            : null,
                      ),
                    ).animate().fadeIn(duration: 250.ms),
                  ),
                if (roomState.isHost) ...[
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed:
                        roomState.isLoading ||
                            status == 'ended' ||
                            quizState.isQuizInProgress
                        ? null
                        : () => context.go('${AppRoutes.genre}/$effectiveCode'),
                    icon: const Icon(Icons.category_rounded),
                    label: const Text('Select Quiz Genre'),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: roomState.isLoading || status != 'waiting'
                        ? null
                        : () => ref.read(roomProvider.notifier).startRoom(),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('Start Quiz Room'),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: roomState.isLoading || status == 'ended'
                        ? null
                        : () => ref.read(roomProvider.notifier).endRoom(),
                    icon: const Icon(Icons.stop_circle_outlined),
                    label: const Text('End Room'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
