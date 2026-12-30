import 'package:flutter/material.dart';

/// Semantic colors and cohesive Indigo/Cyan/Slate Material 3 theme for Quizora.
class AppTheme {
  static const Color primaryIndigo = Color(0xFF4F46E5);
  static const Color accentCyan = Color(0xFF06B6D4);
  static const Color correctEmerald = Color(0xFF10B981);
  static const Color wrongRed = Color(0xFFEF4444);
  static const Color warningAmber = Color(0xFFF59E0B);

  // Light slate palette
  static const Color _lightBg = Color(0xFFF8FAFC);
  static const Color _lightSurface = Color(0xFFFFFFFF);
  static const Color _lightSurfaceSubtle = Color(0xFFF1F5F9);
  static const Color _lightBorder = Color(0xFFE2E8F0);
  static const Color _lightOnSurface = Color(0xFF0F172A);
  static const Color _lightOnSurfaceVariant = Color(0xFF475569);

  // Dark slate palette
  static const Color _darkBg = Color(0xFF0F172A);
  static const Color _darkSurface = Color(0xFF1E293B);
  static const Color _darkSurfaceSubtle = Color(0xFF162032);
  static const Color _darkBorder = Color(0xFF334155);
  static const Color _darkOnSurface = Color(0xFFF8FAFC);
  static const Color _darkOnSurfaceVariant = Color(0xFF94A3B8);

  static ThemeData get lightTheme {
    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: primaryIndigo,
          brightness: Brightness.light,
        ).copyWith(
          primary: primaryIndigo,
          onPrimary: Colors.white,
          primaryContainer: const Color(0xFFE0E7FF),
          onPrimaryContainer: const Color(0xFF1E1B4B),
          secondary: accentCyan,
          onSecondary: Colors.white,
          secondaryContainer: const Color(0xFFCFFAFE),
          onSecondaryContainer: const Color(0xFF164E63),
          error: wrongRed,
          onError: Colors.white,
          errorContainer: const Color(0xFFFEE2E2),
          onErrorContainer: const Color(0xFF7F1D1D),
          surface: _lightSurface,
          onSurface: _lightOnSurface,
          onSurfaceVariant: _lightOnSurfaceVariant,
          surfaceContainerHighest: _lightSurfaceSubtle,
          outline: const Color(0xFFCBD5E1),
          outlineVariant: _lightBorder,
        );

    return _baseTheme(
      colorScheme: colorScheme,
      scaffoldBackground: _lightBg,
      borderColor: _lightBorder,
      correctBg: const Color(0xFFD1FAE5),
      wrongBg: const Color(0xFFFEE2E2),
      warningBg: const Color(0xFFFEF3C7),
    );
  }

  static ThemeData get darkTheme {
    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: primaryIndigo,
          brightness: Brightness.dark,
        ).copyWith(
          primary: const Color(0xFF6366F1),
          onPrimary: Colors.white,
          primaryContainer: const Color(0xFF312E81),
          onPrimaryContainer: const Color(0xFFE0E7FF),
          secondary: accentCyan,
          onSecondary: const Color(0xFF083344),
          secondaryContainer: const Color(0xFF164E63),
          onSecondaryContainer: const Color(0xFFCFFAFE),
          error: wrongRed,
          onError: Colors.white,
          errorContainer: const Color(0xFF450A0A),
          onErrorContainer: const Color(0xFFFECACA),
          surface: _darkSurface,
          onSurface: _darkOnSurface,
          onSurfaceVariant: _darkOnSurfaceVariant,
          surfaceContainerHighest: _darkSurfaceSubtle,
          outline: const Color(0xFF475569),
          outlineVariant: _darkBorder,
        );

    return _baseTheme(
      colorScheme: colorScheme,
      scaffoldBackground: _darkBg,
      borderColor: _darkBorder,
      correctBg: const Color(0xFF064E3B),
      wrongBg: const Color(0xFF450A0A),
      warningBg: const Color(0xFF451A03),
    );
  }

  static ThemeData _baseTheme({
    required ColorScheme colorScheme,
    required Color scaffoldBackground,
    required Color borderColor,
    required Color correctBg,
    required Color wrongBg,
    required Color warningBg,
  }) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBackground,
      extensions: [
        QuizoraColors(
          correct: correctEmerald,
          correctContainer: correctBg,
          wrong: wrongRed,
          wrongContainer: wrongBg,
          warning: warningAmber,
          warningContainer: warningBg,
          accent: accentCyan,
        ),
      ],
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        shape: Border(
          bottom: BorderSide(color: borderColor),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainerHighest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colorScheme.primary, width: 1.8),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          side: BorderSide(color: borderColor, width: 1.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      chipTheme: ChipThemeData(
        side: BorderSide(color: borderColor),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
      cardTheme: CardThemeData(
        color: colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: borderColor),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}

/// Custom semantic colors accessible via `Theme.of(context).extension<QuizoraColors>()`.
class QuizoraColors extends ThemeExtension<QuizoraColors> {
  const QuizoraColors({
    required this.correct,
    required this.correctContainer,
    required this.wrong,
    required this.wrongContainer,
    required this.warning,
    required this.warningContainer,
    required this.accent,
  });

  final Color correct;
  final Color correctContainer;
  final Color wrong;
  final Color wrongContainer;
  final Color warning;
  final Color warningContainer;
  final Color accent;

  @override
  QuizoraColors copyWith({
    Color? correct,
    Color? correctContainer,
    Color? wrong,
    Color? wrongContainer,
    Color? warning,
    Color? warningContainer,
    Color? accent,
  }) {
    return QuizoraColors(
      correct: correct ?? this.correct,
      correctContainer: correctContainer ?? this.correctContainer,
      wrong: wrong ?? this.wrong,
      wrongContainer: wrongContainer ?? this.wrongContainer,
      warning: warning ?? this.warning,
      warningContainer: warningContainer ?? this.warningContainer,
      accent: accent ?? this.accent,
    );
  }

  @override
  QuizoraColors lerp(ThemeExtension<QuizoraColors>? other, double t) {
    if (other is! QuizoraColors) return this;
    return QuizoraColors(
      correct: Color.lerp(correct, other.correct, t) ?? correct,
      correctContainer:
          Color.lerp(correctContainer, other.correctContainer, t) ??
          correctContainer,
      wrong: Color.lerp(wrong, other.wrong, t) ?? wrong,
      wrongContainer:
          Color.lerp(wrongContainer, other.wrongContainer, t) ?? wrongContainer,
      warning: Color.lerp(warning, other.warning, t) ?? warning,
      warningContainer:
          Color.lerp(warningContainer, other.warningContainer, t) ??
          warningContainer,
      accent: Color.lerp(accent, other.accent, t) ?? accent,
    );
  }
}

extension QuizoraThemeExtension on BuildContext {
  QuizoraColors get quizoraColors =>
      Theme.of(this).extension<QuizoraColors>() ??
      const QuizoraColors(
        correct: AppTheme.correctEmerald,
        correctContainer: Color(0xFFD1FAE5),
        wrong: AppTheme.wrongRed,
        wrongContainer: Color(0xFFFEE2E2),
        warning: AppTheme.warningAmber,
        warningContainer: Color(0xFFFEF3C7),
        accent: AppTheme.accentCyan,
      );
}
