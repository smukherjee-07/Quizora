import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_router.dart';
import '../../core/app_theme.dart';
import '../../core/quizora_widgets.dart';
import '../../providers/room_provider.dart';

class JoinRoomScreen extends ConsumerStatefulWidget {
  const JoinRoomScreen({
    super.key,
    this.initialRoomCode,
  });

  final String? initialRoomCode;

  @override
  ConsumerState<JoinRoomScreen> createState() => _JoinRoomScreenState();
}

class _JoinRoomScreenState extends ConsumerState<JoinRoomScreen> {
  late final TextEditingController _roomCodeController;
  final _playerNameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _roomCodeController = TextEditingController(
      text: widget.initialRoomCode?.toUpperCase() ?? '',
    );
  }

  @override
  void dispose() {
    _roomCodeController.dispose();
    _playerNameController.dispose();
    super.dispose();
  }

  Future<void> _handleJoinRoom() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final code = _roomCodeController.text.trim().toUpperCase();
    final name = _playerNameController.text.trim();

    final joinedCode = await ref
        .read(roomProvider.notifier)
        .joinRoom(code, name);

    if (!mounted) return;
    if (joinedCode != null) {
      context.go('${AppRoutes.lobby}/$joinedCode');
    }
  }

  @override
  Widget build(BuildContext context) {
    final roomState = ref.watch(roomProvider);
    final quizoraColors = context.quizoraColors;

    return Scaffold(
      backgroundColor: AppTheme.arenaCanvas,
      appBar: AppBar(
        title: const QuizoraLogoMark(title: 'Join Room'),
        leading: IconButton(
          tooltip: 'Back to Home',
          onPressed: () => context.go(AppRoutes.home),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'Enter Room Details',
                          style: TextStyle(
                            color: AppTheme.textPrimary,
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Type the 6-character code shared by your host.',
                          style: TextStyle(
                            color: AppTheme.textMuted,
                            fontSize: 13.5,
                          ),
                        ),
                        const SizedBox(height: 20),
                        TextFormField(
                          controller: _roomCodeController,
                          textCapitalization: TextCapitalization.characters,
                          maxLength: 6,
                          style: const TextStyle(
                            letterSpacing: 2.4,
                            fontWeight: FontWeight.w600,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Room Code',
                            hintText: 'e.g. A7K9P2',
                            prefixIcon: Icon(
                              Icons.tag_rounded,
                              color: AppTheme.textMuted,
                            ),
                            counterText: '',
                          ),
                          validator: (value) {
                            final trimmed = value?.trim() ?? '';
                            if (trimmed.length != 6) {
                              return 'Room code must be 6 characters';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _playerNameController,
                          textInputAction: TextInputAction.done,
                          decoration: const InputDecoration(
                            labelText: 'Your Display Name',
                            hintText: 'e.g. Jordan',
                            prefixIcon: Icon(
                              Icons.person_outline_rounded,
                              color: AppTheme.textMuted,
                            ),
                          ),
                          validator: (value) {
                            final trimmed = value?.trim() ?? '';
                            if (trimmed.length < 2 || trimmed.length > 24) {
                              return 'Enter 2 to 24 characters';
                            }
                            return null;
                          },
                          onFieldSubmitted: (_) => _handleJoinRoom(),
                        ),
                        if (roomState.errorMessage != null) ...[
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: quizoraColors.wrongContainer,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: quizoraColors.wrongBorder,
                              ),
                            ),
                            child: Text(
                              roomState.errorMessage!,
                              style: TextStyle(
                                color: quizoraColors.wrong,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 22),
                        CoralGradientButton(
                          label: roomState.isLoading
                              ? 'Joining...'
                              : 'Join Lobby',
                          icon: Icons.login_rounded,
                          isLoading: roomState.isLoading,
                          onPressed: roomState.isLoading
                              ? null
                              : _handleJoinRoom,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
