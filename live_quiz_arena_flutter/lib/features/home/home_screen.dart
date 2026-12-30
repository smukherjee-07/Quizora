import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_router.dart';
import '../../core/app_theme.dart';
import '../../core/quizora_widgets.dart';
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

  void _showHowItWorks() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('How Quizora Works'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _StepRow(
              step: '1',
              title: 'Create or Join a Room',
              body: 'Hosts create a 6-character code and QR for players.',
            ),
            SizedBox(height: 12),
            _StepRow(
              step: '2',
              title: 'Pick a Genre or Custom Topic',
              body:
                  'Choose a preset or enter any custom topic powered by Gemini AI.',
            ),
            SizedBox(height: 12),
            _StepRow(
              step: '3',
              title: 'Compete Live & Rank Up',
              body:
                  'Answer timed questions for accuracy and speed bonus points.',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final roomState = ref.watch(roomProvider);
    final quizoraColors = context.quizoraColors;
    final savedSession = roomState.hasRejoinableSession
        ? roomState.savedSession
        : null;

    return Scaffold(
      backgroundColor: AppTheme.homeCanvas,
      body: AmbientHomeBackground(
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(roomState),
              Expanded(
                child: ScrollConfiguration(
                  behavior: const _NoScrollbarBehavior(),
                  child: Center(
                    child: SingleChildScrollView(
                      physics: const ClampingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 24,
                      ),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 500),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Hero pill badge
                            Center(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF191F30),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: AppTheme.homeGlassBorder,
                                  ),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.bolt_rounded,
                                      size: 14,
                                      color: AppTheme.peachTint,
                                    ),
                                    SizedBox(width: 6),
                                    Text(
                                      'REAL-TIME MULTIPLAYER TRIVIA',
                                      style: TextStyle(
                                        color: Color(0xFFD5DCE9),
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 1.1,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ).animate().fadeIn(duration: 300.ms),
                            const SizedBox(height: 18),
                            // Large bold hero title with soft peach/coral tint
                            Center(
                                  child: ShaderMask(
                                    blendMode: BlendMode.srcIn,
                                    shaderCallback: (bounds) => AppTheme
                                        .heroTitleGradient
                                        .createShader(bounds),
                                    child: const Text(
                                      'Quizora',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 60,
                                        height: 1.05,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: -1.8,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                )
                                .animate()
                                .fadeIn(delay: 60.ms, duration: 350.ms)
                                .slideY(begin: 0.06, end: 0),
                            const SizedBox(height: 10),
                            const Text(
                              'Multiplayer real-time quiz arena',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppTheme.textMuted,
                                fontSize: 16,
                                fontWeight: FontWeight.w400,
                                letterSpacing: 0.1,
                              ),
                            ).animate().fadeIn(delay: 110.ms, duration: 320.ms),

                            if (savedSession != null) ...[
                              const SizedBox(height: 22),
                              _buildRejoinBanner(
                                savedSession.roomCode,
                                savedSession.roomStatus,
                                savedSession.displayName,
                                savedSession.isHost,
                                roomState.isRejoining,
                                quizoraColors,
                              ),
                            ],

                            const SizedBox(height: 28),
                            // Frosted-matte Host a Quiz Room card
                            _buildGlassCard(
                                  child: Form(
                                    key: _formKey,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        const Text(
                                          'Host a Quiz Room',
                                          style: TextStyle(
                                            color: AppTheme.textPrimary,
                                            fontSize: 18,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: -0.2,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        const Text(
                                          'Create a private lobby and invite players in seconds.',
                                          style: TextStyle(
                                            color: AppTheme.textMuted,
                                            fontSize: 13,
                                          ),
                                        ),
                                        const SizedBox(height: 18),
                                        TextFormField(
                                          controller: _hostNameController,
                                          textInputAction: TextInputAction.done,
                                          style: const TextStyle(
                                            color: AppTheme.textPrimary,
                                          ),
                                          decoration: InputDecoration(
                                            labelText:
                                                'Enter Your Display Name',
                                            hintText: 'e.g. Alex',
                                            prefixIcon: const Icon(
                                              Icons.person_outline_rounded,
                                              color: AppTheme.textMuted,
                                              size: 20,
                                            ),
                                            fillColor: const Color(0xFF0E131F),
                                            enabledBorder: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(
                                                    12,
                                                  ),
                                              borderSide: const BorderSide(
                                                color: AppTheme.homeGlassBorder,
                                              ),
                                            ),
                                          ),
                                          validator: (value) {
                                            final trimmed = value?.trim() ?? '';
                                            if (trimmed.length < 2 ||
                                                trimmed.length > 24) {
                                              return 'Enter 2 to 24 characters';
                                            }
                                            return null;
                                          },
                                          onFieldSubmitted: (_) =>
                                              _handleCreateRoom(),
                                        ),
                                        if (roomState.errorMessage != null) ...[
                                          const SizedBox(height: 12),
                                          Container(
                                            padding: const EdgeInsets.all(10),
                                            decoration: BoxDecoration(
                                              color:
                                                  quizoraColors.wrongContainer,
                                              borderRadius:
                                                  BorderRadius.circular(
                                                    10,
                                                  ),
                                              border: Border.all(
                                                color:
                                                    quizoraColors.wrongBorder,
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
                                        const SizedBox(height: 16),
                                        CoralGradientButton(
                                          label: roomState.isLoading
                                              ? 'Creating Room...'
                                              : '+ Create Room',
                                          isLoading: roomState.isLoading,
                                          onPressed:
                                              roomState.isLoading ||
                                                  roomState.isRejoining
                                              ? null
                                              : _handleCreateRoom,
                                        ),
                                        const SizedBox(height: 18),
                                        const Row(
                                          children: [
                                            Expanded(
                                              child: Divider(
                                                color: AppTheme.homeGlassBorder,
                                                height: 1,
                                              ),
                                            ),
                                            Padding(
                                              padding: EdgeInsets.symmetric(
                                                horizontal: 14,
                                              ),
                                              child: Text(
                                                'or',
                                                style: TextStyle(
                                                  color: AppTheme.textMuted,
                                                  fontSize: 12.5,
                                                ),
                                              ),
                                            ),
                                            Expanded(
                                              child: Divider(
                                                color: AppTheme.homeGlassBorder,
                                                height: 1,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 16),
                                        OutlinedButton.icon(
                                          onPressed:
                                              roomState.isLoading ||
                                                  roomState.isRejoining
                                              ? null
                                              : () {
                                                  ref
                                                      .read(
                                                        roomProvider.notifier,
                                                      )
                                                      .clearError();
                                                  context.push(AppRoutes.join);
                                                },
                                          style: OutlinedButton.styleFrom(
                                            backgroundColor: const Color(
                                              0xFF101522,
                                            ),
                                            side: const BorderSide(
                                              color: AppTheme.homeGlassBorder,
                                            ),
                                            minimumSize: const Size.fromHeight(
                                              46,
                                            ),
                                          ),
                                          icon: const Icon(
                                            Icons.login_rounded,
                                            size: 18,
                                          ),
                                          label: const Text(
                                            'Join Existing Room',
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        const Text(
                                          'Enter 6-digit Room Code',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            color: Color(0xFF7B88A3),
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                                .animate()
                                .fadeIn(delay: 140.ms, duration: 350.ms)
                                .slideY(begin: 0.04, end: 0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(RoomState roomState) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      decoration: BoxDecoration(
        color: AppTheme.homeCanvas.withValues(alpha: 0.55),
        border: Border(
          bottom: BorderSide(
            color: AppTheme.homeGlassBorder.withValues(alpha: 0.55),
          ),
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 620;
              return Row(
                children: [
                  const QuizoraLogoMark(showLiveBadge: true),
                  const Spacer(),
                  if (!compact) ...[
                    TextButton(
                      onPressed: _showHowItWorks,
                      child: const Text('How It Works'),
                    ),
                    const SizedBox(width: 10),
                  ],
                  OutlinedButton(
                    onPressed: roomState.isLoading || roomState.isRejoining
                        ? null
                        : () {
                            ref.read(roomProvider.notifier).clearError();
                            context.push(AppRoutes.join);
                          },
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 38),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      backgroundColor: const Color(0xFF151B28),
                      side: const BorderSide(color: AppTheme.homeGlassBorder),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'Enter Room Code',
                      style: TextStyle(fontSize: 13),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildGlassCard({required Widget child}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppTheme.homeGlassCard,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppTheme.homeGlassBorder),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.32),
                blurRadius: 36,
                offset: const Offset(0, 18),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }

  Widget _buildRejoinBanner(
    String roomCode,
    String? roomStatus,
    String? displayName,
    bool isHost,
    bool isRejoining,
    QuizoraColors quizoraColors,
  ) {
    final isLive = roomStatus == 'inProgress';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.selectPeriwinkleTint.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.selectPeriwinkle.withValues(alpha: 0.6),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.history_rounded,
                color: AppTheme.selectPeriwinkle,
                size: 19,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Active Room • #$roomCode',
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: isLive
                      ? quizoraColors.correctContainer
                      : const Color(0xFF1A2033),
                  borderRadius: BorderRadius.circular(7),
                  border: Border.all(
                    color: isLive
                        ? quizoraColors.correctBorder
                        : AppTheme.arenaBorder,
                  ),
                ),
                child: Text(
                  isLive ? 'LIVE' : 'WAITING',
                  style: TextStyle(
                    color: isLive
                        ? quizoraColors.correct
                        : AppTheme.selectPeriwinkle,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Signed in as ${displayName ?? (isHost ? 'Host' : 'Player')} '
            '(${isHost ? 'Host' : 'Player'}). Jump right back in.',
            style: const TextStyle(color: AppTheme.textMuted, fontSize: 12.5),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: CoralGradientButton(
                  label: isRejoining ? 'Rejoining...' : 'Rejoin Room',
                  icon: Icons.login_rounded,
                  height: 40,
                  isLoading: isRejoining,
                  onPressed: isRejoining ? null : _handleRejoin,
                ),
              ),
              const SizedBox(width: 8),
              TextButton(
                onPressed: isRejoining
                    ? null
                    : () =>
                          ref.read(roomProvider.notifier).dismissSavedSession(),
                child: const Text('Dismiss'),
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(duration: 240.ms).slideY(begin: -0.04, end: 0);
  }
}

class _NoScrollbarBehavior extends ScrollBehavior {
  const _NoScrollbarBehavior();

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return child;
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.step,
    required this.title,
    required this.body,
  });

  final String step;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 24,
          height: 24,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppTheme.selectPeriwinkleTint,
            borderRadius: BorderRadius.circular(7),
            border: Border.all(
              color: AppTheme.selectPeriwinkle.withValues(alpha: 0.6),
            ),
          ),
          child: Text(
            step,
            style: const TextStyle(
              color: AppTheme.selectPeriwinkle,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.w600,
                  fontSize: 13.5,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                body,
                style: const TextStyle(
                  color: AppTheme.textMuted,
                  fontSize: 12.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
