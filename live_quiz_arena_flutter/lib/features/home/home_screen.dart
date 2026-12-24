import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_router.dart';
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

  @override
  Widget build(BuildContext context) {
    final roomState = ref.watch(roomProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(
                        Icons.quiz_rounded,
                        size: 64,
                        color: colorScheme.primary,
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
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Multiplayer real-time quiz arena',
                    textAlign: TextAlign.center,
                    style: textTheme.bodyLarge?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 32),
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
                              Text(
                                roomState.errorMessage!,
                                style: TextStyle(color: colorScheme.error),
                              ),
                            ],
                            const SizedBox(height: 16),
                            FilledButton.icon(
                              onPressed: roomState.isLoading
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
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: roomState.isLoading
                        ? null
                        : () {
                            ref.read(roomProvider.notifier).clearError();
                            context.push(AppRoutes.join);
                          },
                    icon: const Icon(Icons.login_rounded),
                    label: const Text('Join Existing Room'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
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
