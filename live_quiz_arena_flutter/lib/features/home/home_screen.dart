import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_router.dart';
import '../../core/app_theme.dart';
import '../../providers/room_provider.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _hostNameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(roomProvider.notifier).checkSavedSession();
    });
  }

  @override
  void dispose() {
    _hostNameController.dispose();
    super.dispose();
  }

  Future<void> _handleCreateRoom() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final roomCode = await ref
        .read(roomProvider.notifier)
        .createRoom(_hostNameController.text.trim());

    if (!mounted) return;
    if (roomCode != null) {
      context.go('${AppRoutes.lobby}/$roomCode');
    }
  }

  Future<void> _handleRejoin() async {
    final room = await ref.read(roomProvider.notifier).rejoinSavedRoom();
    if (!mounted || room == null) return;

    if (room.status == 'inProgress') {
      context.go('${AppRoutes.question}/${room.code}');
    } else {
      context.go('${AppRoutes.lobby}/${room.code}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final roomState = ref.watch(roomProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final quizoraColors = context.quizoraColors;
    final textTheme = Theme.of(context).textTheme;
    final savedSession = roomState.hasRejoinableSession
        ? roomState.savedSession
        : null;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                        child: Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                colorScheme.primary,
                                quizoraColors.accent,
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Icon(
                            Icons.quiz_rounded,
                            size: 38,
                            color: Colors.white,
                          ),
                        ),
                      )
                      .animate()
                      .fadeIn(duration: 350.ms)
                      .scale(begin: const Offset(0.9, 0.9)),
                  const SizedBox(height: 16),
                  Text(
                    'Quizora',
                    textAlign: TextAlign.center,
                    style: textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Multiplayer real-time quiz arena',
                    textAlign: TextAlign.center,
                    style: textTheme.bodyLarge?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (savedSession != null) ...[
                    const SizedBox(height: 24),
                    Card(
                      color: colorScheme.primaryContainer,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                        side: BorderSide(
                          color: colorScheme.primary.withValues(alpha: 0.45),
                          width: 1.4,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.history_rounded,
                                  color: colorScheme.primary,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Active Room • ${savedSession.roomCode}',
                                    style: textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: colorScheme.onPrimaryContainer,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color:
                                        savedSession.roomStatus == 'inProgress'
                                        ? quizoraColors.correctContainer
                                        : colorScheme.surface,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    savedSession.roomStatus == 'inProgress'
                                        ? 'LIVE'
                                        : 'WAITING',
                                    style: textTheme.labelSmall?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color:
                                          savedSession.roomStatus ==
                                              'inProgress'
                                          ? quizoraColors.correct
                                          : colorScheme.primary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Signed in as '
                              '${savedSession.displayName ?? (savedSession.isHost ? 'Host' : 'Player')}'
                              ' (${savedSession.isHost ? 'Host' : 'Player'}). '
                              'Jump back right where you left off.',
                              style: textTheme.bodySmall?.copyWith(
                                color: colorScheme.onPrimaryContainer,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: FilledButton.icon(
                                    onPressed: roomState.isRejoining
                                        ? null
                                        : _handleRejoin,
                                    icon: roomState.isRejoining
                                        ? const SizedBox(
                                            width: 16,
                                            height: 16,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                            ),
                                          )
                                        : const Icon(
                                            Icons.login_rounded,
                                            size: 18,
                                          ),
                                    label: Text(
                                      roomState.isRejoining
                                          ? 'Rejoining...'
                                          : 'Rejoin Room',
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                TextButton(
                                  onPressed: roomState.isRejoining
                                      ? null
                                      : () => ref
                                            .read(roomProvider.notifier)
                                            .dismissSavedSession(),
                                  child: const Text('Dismiss'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ).animate().fadeIn(duration: 280.ms).slideY(begin: -0.05),
                  ],
                  const SizedBox(height: 24),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Host a Quiz Room',
                              style: textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _hostNameController,
                              textInputAction: TextInputAction.done,
                              decoration: const InputDecoration(
                                labelText: 'Your Display Name',
                                hintText: 'e.g. Alex',
                                prefixIcon: Icon(Icons.person_outline),
                              ),
                              validator: (value) {
                                final trimmed = value?.trim() ?? '';
                                if (trimmed.length < 2 || trimmed.length > 24) {
                                  return 'Enter 2 to 24 characters';
                                }
                                return null;
                              },
                              onFieldSubmitted: (_) => _handleCreateRoom(),
                            ),
                            if (roomState.errorMessage != null) ...[
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: quizoraColors.wrongContainer,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  roomState.errorMessage!,
                                  style: TextStyle(color: quizoraColors.wrong),
                                ),
                              ),
                            ],
                            const SizedBox(height: 16),
                            FilledButton.icon(
                              onPressed:
                                  roomState.isLoading || roomState.isRejoining
                                  ? null
                                  : _handleCreateRoom,
                              icon: roomState.isLoading
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.add_circle_outline),
                              label: Text(
                                roomState.isLoading
                                    ? 'Creating Room...'
                                    : 'Create Room',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ).animate().fadeIn(delay: 100.ms, duration: 350.ms),
                  const SizedBox(height: 14),
                  OutlinedButton.icon(
                    onPressed: roomState.isLoading || roomState.isRejoining
                        ? null
                        : () {
                            ref.read(roomProvider.notifier).clearError();
                            context.push(AppRoutes.join);
                          },
                    icon: const Icon(Icons.login_rounded),
                    label: const Text('Join Existing Room'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
