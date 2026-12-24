import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_router.dart';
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
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Join Room'),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextFormField(
                          controller: _roomCodeController,
                          textCapitalization: TextCapitalization.characters,
                          maxLength: 6,
                          decoration: const InputDecoration(
                            labelText: 'Room Code',
                            hintText: 'e.g. A7K9P2',
                            prefixIcon: Icon(Icons.tag_rounded),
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
                            prefixIcon: Icon(Icons.person_outline),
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
                          Text(
                            roomState.errorMessage!,
                            style: TextStyle(color: colorScheme.error),
                          ),
                        ],
                        const SizedBox(height: 20),
                        FilledButton.icon(
                          onPressed: roomState.isLoading
                              ? null
                              : _handleJoinRoom,
                          icon: roomState.isLoading
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.login_rounded),
                          label: Text(
                            roomState.isLoading ? 'Joining...' : 'Join Lobby',
                          ),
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
