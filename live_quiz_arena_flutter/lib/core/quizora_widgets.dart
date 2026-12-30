import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'app_theme.dart';

/// Matte dark Home backdrop (`#0E111B`) with soft ambient radial glows
/// (warm coral/rose left, muted emerald/teal right, subtle indigo center)
/// and a very faint dot grid masked radially near the edges.
class AmbientHomeBackground extends StatelessWidget {
  const AmbientHomeBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: AppTheme.homeCanvas),
        const IgnorePointer(
          child: CustomPaint(
            painter: _AmbientGlowPainter(),
          ),
        ),
        const IgnorePointer(
          child: CustomPaint(
            painter: _MaskedDotGridPainter(),
          ),
        ),
        child,
      ],
    );
  }
}

class _AmbientGlowPainter extends CustomPainter {
  const _AmbientGlowPainter();

  @override
  void paint(Canvas canvas, Size size) {
    void drawGlow(Offset center, double radius, Color color, double alpha) {
      final rect = Rect.fromCircle(center: center, radius: radius);
      final paint = Paint()
        ..shader = RadialGradient(
          colors: [
            color.withValues(alpha: alpha),
            color.withValues(alpha: alpha * 0.35),
            color.withValues(alpha: 0),
          ],
          stops: const [0.0, 0.45, 1.0],
        ).createShader(rect);
      canvas.drawCircle(center, radius, paint);
    }

    final base = math.max(size.width, size.height);
    // Warm coral/rose glow on left
    drawGlow(
      Offset(size.width * 0.14, size.height * 0.36),
      base * 0.42,
      const Color(0xFFE06D5E),
      0.16,
    );
    // Muted emerald/teal glow on right
    drawGlow(
      Offset(size.width * 0.86, size.height * 0.44),
      base * 0.40,
      const Color(0xFF1F9D85),
      0.13,
    );
    // Subtle indigo center lift
    drawGlow(
      Offset(size.width * 0.5, size.height * 0.28),
      base * 0.36,
      const Color(0xFF565CC4),
      0.11,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _MaskedDotGridPainter extends CustomPainter {
  const _MaskedDotGridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const spacing = 28.0;
    final center = Offset(size.width * 0.5, size.height * 0.46);
    final maxRadius = math.max(size.width, size.height) * 0.56;
    final paint = Paint()..style = PaintingStyle.fill;

    for (double y = spacing * 0.5; y < size.height; y += spacing) {
      for (double x = spacing * 0.5; x < size.width; x += spacing) {
        final dist = (Offset(x, y) - center).distance;
        final fade = (1.0 - (dist / maxRadius)).clamp(0.0, 1.0);
        if (fade <= 0.04) continue;
        paint.color = const Color(0xFF9AA6BD).withValues(alpha: 0.10 * fade);
        canvas.drawCircle(Offset(x, y), 1.05, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Lifted slate backdrop (`#141923`) for inner Arena screens (Lobby & Genre)
/// with subtle low-opacity ambient radial glows (indigo/violet top-left,
/// muted coral/teal bottom-right) and a top hairline gradient divider.
class ArenaAmbientBackground extends StatelessWidget {
  const ArenaAmbientBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: AppTheme.arenaCanvas),
        const IgnorePointer(
          child: CustomPaint(
            painter: _ArenaAmbientGlowPainter(),
          ),
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: IgnorePointer(
            child: Container(
              height: 1.2,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.transparent,
                    AppTheme.selectPeriwinkle.withValues(alpha: 0.45),
                    AppTheme.coralStart.withValues(alpha: 0.35),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class _ArenaAmbientGlowPainter extends CustomPainter {
  const _ArenaAmbientGlowPainter();

  @override
  void paint(Canvas canvas, Size size) {
    void drawGlow(Offset center, double radius, Color color, double alpha) {
      final rect = Rect.fromCircle(center: center, radius: radius);
      final paint = Paint()
        ..shader = RadialGradient(
          colors: [
            color.withValues(alpha: alpha),
            color.withValues(alpha: alpha * 0.35),
            color.withValues(alpha: 0),
          ],
          stops: const [0.0, 0.5, 1.0],
        ).createShader(rect);
      canvas.drawCircle(center, radius, paint);
    }

    final base = math.max(size.width, size.height);
    // Soft indigo/violet glow top-left
    drawGlow(
      Offset(size.width * 0.12, size.height * 0.10),
      base * 0.44,
      const Color(0xFF6366F1),
      0.11,
    );
    // Muted coral glow bottom-right
    drawGlow(
      Offset(size.width * 0.88, size.height * 0.88),
      base * 0.38,
      const Color(0xFFE06D5E),
      0.085,
    );
    // Very faint teal balance right-mid
    drawGlow(
      Offset(size.width * 0.80, size.height * 0.72),
      base * 0.28,
      const Color(0xFF1E9B87),
      0.065,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Elevated `#1E2534` card with rounded 20px corners and a crisp top-edge
/// highlight (`rgba(255,255,255,0.08)`).
class ArenaSurfaceCard extends StatelessWidget {
  const ArenaSurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(22),
    this.radius = 20,
    this.color,
    this.borderColor,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color? color;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: 0.08),
            borderColor ?? AppTheme.arenaBorder,
          ],
          stops: const [0.0, 0.28],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.22),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.all(1),
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          color: color ?? AppTheme.arenaCard,
          borderRadius: BorderRadius.circular(radius - 1),
        ),
        child: child,
      ),
    );
  }
}

/// Primary coral-to-amber gradient button with crisp disabled/loading states.
class CoralGradientButton extends StatelessWidget {
  const CoralGradientButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.height = 48,
    this.expanded = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final double height;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !isLoading;

    final content = AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        gradient: enabled ? AppTheme.primaryGradient : null,
        color: enabled ? null : const Color(0xFF2B3447),
        borderRadius: BorderRadius.circular(12),
        border: enabled
            ? null
            : Border.all(color: AppTheme.arenaBorder.withValues(alpha: 0.9)),
        boxShadow: enabled
            ? [
                BoxShadow(
                  color: AppTheme.coralStart.withValues(alpha: 0.24),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: enabled ? onPressed : null,
          child: Row(
            mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isLoading) ...[
                const SizedBox(
                  width: 17,
                  height: 17,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 10),
              ] else if (icon != null) ...[
                Icon(
                  icon,
                  size: 18,
                  color: enabled ? Colors.white : AppTheme.textMuted,
                ),
                const SizedBox(width: 8),
              ],
              Text(
                label,
                style: TextStyle(
                  color: enabled ? Colors.white : AppTheme.textMuted,
                  fontWeight: FontWeight.w600,
                  fontSize: 14.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    return expanded
        ? SizedBox(width: double.infinity, child: content)
        : content;
  }
}

/// Quizora brand mark used in the Home header and Arena top bar.
class QuizoraLogoMark extends StatelessWidget {
  const QuizoraLogoMark({
    super.key,
    this.showLiveBadge = false,
    this.title = 'Quizora',
  });

  final bool showLiveBadge;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            gradient: AppTheme.primaryGradient,
            borderRadius: BorderRadius.circular(9),
          ),
          child: const Icon(
            Icons.quiz_rounded,
            color: Colors.white,
            size: 18,
          ),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 16.5,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
          ),
        ),
        if (showLiveBadge) ...[
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
            decoration: BoxDecoration(
              color: AppTheme.liveBadge.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: AppTheme.liveBadge.withValues(alpha: 0.55),
              ),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.circle, size: 6, color: AppTheme.liveBadge),
                SizedBox(width: 4),
                Text(
                  'LIVE',
                  style: TextStyle(
                    color: Color(0xFFFF8F8F),
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// Circular/ringed countdown timer used in the Arena top bar.
class CountdownRing extends StatelessWidget {
  const CountdownRing({
    super.key,
    required this.remainingSeconds,
    required this.progress,
    required this.color,
    this.size = 42,
  });

  final int remainingSeconds;
  final double progress;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: TweenAnimationBuilder<double>(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOut,
        tween: Tween<double>(end: progress.clamp(0.0, 1.0)),
        builder: (context, value, _) {
          return Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: size,
                height: size,
                child: CircularProgressIndicator(
                  value: value,
                  strokeWidth: 3.5,
                  color: color,
                  backgroundColor: AppTheme.arenaBorder,
                ),
              ),
              Text(
                remainingSeconds <= 0 ? '0' : '$remainingSeconds',
                style: TextStyle(
                  color: color,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Compact pill chip for Arena metadata (`#Room XXXX`, player count, genre).
class ArenaPill extends StatelessWidget {
  const ArenaPill({
    super.key,
    required this.label,
    this.leading,
    this.backgroundColor,
    this.borderColor,
    this.textColor,
  });

  final String label;
  final Widget? leading;
  final Color? backgroundColor;
  final Color? borderColor;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor ?? AppTheme.arenaCardSubtle,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor ?? AppTheme.arenaBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leading != null) ...[
            leading!,
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: TextStyle(
              color: textColor ?? AppTheme.textPrimary,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
