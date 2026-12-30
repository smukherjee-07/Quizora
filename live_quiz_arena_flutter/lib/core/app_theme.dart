import 'package:flutter/material.dart';

/// Quizora dark-first palette matching the matte home and lifted arena screens.
class AppTheme {
  // Home canvas (matte dark)
  static const Color homeCanvas = Color(0xFF0E111B);
  static const Color homeGlassCard = Color(0xCC151B28);
  static const Color homeGlassBorder = Color(0xFF283145);

  // Inner / Arena canvas (lifted slate)
  static const Color arenaCanvas = Color(0xFF141923);
  static const Color arenaCard = Color(0xFF1E2534);
  static const Color arenaCardSubtle = Color(0xFF171D2A);
  static const Color arenaBorder = Color(0xFF2D374B);

  // Typography
  static const Color textPrimary = Color(0xFFF3F6FB);
  static const Color textMuted = Color(0xFF9AA6BD);

  // Brand & Accents
  static const Color coralStart = Color(0xFFF97362);
  static const Color amberEnd = Color(0xFFF59E0B);
  static const Color peachTint = Color(0xFFFFC2B3);
  static const Color liveBadge = Color(0xFFE85454);
  static const Color liveDot = Color(0xFF22C55E);

  // Selection (periwinkle/indigo)
  static const Color selectPeriwinkle = Color(0xFF7C83FD);
  static const Color selectPeriwinkleTint = Color(0xFF232846);

  // Semantic matte feedback
  static const Color correctEmerald = Color(0xFF10B981);
  static const Color correctSurface = Color(0xFF132C27);
  static const Color correctBorder = Color(0xFF1E6B56);

  static const Color wrongRose = Color(0xFFEF4444);
  static const Color wrongSurface = Color(0xFF2F1B24);
  static const Color wrongBorder = Color(0xFF7D313F);

  static const Color warningAmber = Color(0xFFF59E0B);
  static const Color warningSurface = Color(0xFF2D2315);
  static const Color warningBorder = Color(0xFF7F5B1E);

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [coralStart, amberEnd],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient heroTitleGradient = LinearGradient(
    colors: [Color(0xFFFFE1D6), Color(0xFFFF9A84)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static ThemeData get darkTheme {
    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: selectPeriwinkle,
          brightness: Brightness.dark,
        ).copyWith(
          primary: selectPeriwinkle,
          onPrimary: Colors.white,
          primaryContainer: selectPeriwinkleTint,
          onPrimaryContainer: textPrimary,
          secondary: coralStart,
          onSecondary: Colors.white,
          secondaryContainer: const Color(0xFF2E2226),
          onSecondaryContainer: peachTint,
          error: wrongRose,
          onError: Colors.white,
          errorContainer: wrongSurface,
          onErrorContainer: const Color(0xFFFCA5A5),
          surface: arenaCard,
          onSurface: textPrimary,
          onSurfaceVariant: textMuted,
          surfaceContainerHighest: arenaCardSubtle,
          outline: const Color(0xFF3E4A63),
          outlineVariant: arenaBorder,
        );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: arenaCanvas,
      dividerColor: arenaBorder,
      extensions: const [
        QuizoraColors(
          correct: correctEmerald,
          correctContainer: correctSurface,
          correctBorder: correctBorder,
          wrong: wrongRose,
          wrongContainer: wrongSurface,
          wrongBorder: wrongBorder,
          warning: warningAmber,
          warningContainer: warningSurface,
          warningBorder: warningBorder,
          accent: coralStart,
          select: selectPeriwinkle,
          selectTint: selectPeriwinkleTint,
        ),
      ],
      textTheme: ThemeData.dark().textTheme.apply(
        bodyColor: textPrimary,
        displayColor: textPrimary,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: arenaCard,
        foregroundColor: textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        shape: Border(
          bottom: BorderSide(color: arenaBorder),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: arenaCardSubtle,
        hintStyle: const TextStyle(color: Color(0xFF6F7C96)),
        labelStyle: const TextStyle(color: textMuted),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: arenaBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: arenaBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: selectPeriwinkle, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: wrongRose),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: coralStart,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: textPrimary,
          backgroundColor: arenaCardSubtle.withValues(alpha: 0.65),
          minimumSize: const Size.fromHeight(48),
          side: const BorderSide(color: arenaBorder, width: 1.1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: textMuted,
          textStyle: const TextStyle(fontWeight: FontWeight.w500),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: arenaCardSubtle,
        selectedColor: selectPeriwinkleTint,
        side: const BorderSide(color: arenaBorder),
        labelStyle: const TextStyle(color: textPrimary),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
      cardTheme: CardThemeData(
        color: arenaCard,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: arenaBorder),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: arenaCard,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: arenaBorder),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: arenaCard,
        contentTextStyle: const TextStyle(color: textPrimary),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: arenaBorder),
        ),
      ),
    );
  }
}

/// Semantic colors accessible via `context.quizoraColors`.
class QuizoraColors extends ThemeExtension<QuizoraColors> {
  const QuizoraColors({
    required this.correct,
    required this.correctContainer,
    required this.correctBorder,
    required this.wrong,
    required this.wrongContainer,
    required this.wrongBorder,
    required this.warning,
    required this.warningContainer,
    required this.warningBorder,
    required this.accent,
    required this.select,
    required this.selectTint,
  });

  final Color correct;
  final Color correctContainer;
  final Color correctBorder;
  final Color wrong;
  final Color wrongContainer;
  final Color wrongBorder;
  final Color warning;
  final Color warningContainer;
  final Color warningBorder;
  final Color accent;
  final Color select;
  final Color selectTint;

  @override
  QuizoraColors copyWith({
    Color? correct,
    Color? correctContainer,
    Color? correctBorder,
    Color? wrong,
    Color? wrongContainer,
    Color? wrongBorder,
    Color? warning,
    Color? warningContainer,
    Color? warningBorder,
    Color? accent,
    Color? select,
    Color? selectTint,
  }) {
    return QuizoraColors(
      correct: correct ?? this.correct,
      correctContainer: correctContainer ?? this.correctContainer,
      correctBorder: correctBorder ?? this.correctBorder,
      wrong: wrong ?? this.wrong,
      wrongContainer: wrongContainer ?? this.wrongContainer,
      wrongBorder: wrongBorder ?? this.wrongBorder,
      warning: warning ?? this.warning,
      warningContainer: warningContainer ?? this.warningContainer,
      warningBorder: warningBorder ?? this.warningBorder,
      accent: accent ?? this.accent,
      select: select ?? this.select,
      selectTint: selectTint ?? this.selectTint,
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
      correctBorder:
          Color.lerp(correctBorder, other.correctBorder, t) ?? correctBorder,
      wrong: Color.lerp(wrong, other.wrong, t) ?? wrong,
      wrongContainer:
          Color.lerp(wrongContainer, other.wrongContainer, t) ?? wrongContainer,
      wrongBorder: Color.lerp(wrongBorder, other.wrongBorder, t) ?? wrongBorder,
      warning: Color.lerp(warning, other.warning, t) ?? warning,
      warningContainer:
          Color.lerp(warningContainer, other.warningContainer, t) ??
          warningContainer,
      warningBorder:
          Color.lerp(warningBorder, other.warningBorder, t) ?? warningBorder,
      accent: Color.lerp(accent, other.accent, t) ?? accent,
      select: Color.lerp(select, other.select, t) ?? select,
      selectTint: Color.lerp(selectTint, other.selectTint, t) ?? selectTint,
    );
  }
}

extension QuizoraThemeExtension on BuildContext {
  QuizoraColors get quizoraColors =>
      Theme.of(this).extension<QuizoraColors>() ??
      const QuizoraColors(
        correct: AppTheme.correctEmerald,
        correctContainer: AppTheme.correctSurface,
        correctBorder: AppTheme.correctBorder,
        wrong: AppTheme.wrongRose,
        wrongContainer: AppTheme.wrongSurface,
        wrongBorder: AppTheme.wrongBorder,
        warning: AppTheme.warningAmber,
        warningContainer: AppTheme.warningSurface,
        warningBorder: AppTheme.warningBorder,
        accent: AppTheme.coralStart,
        select: AppTheme.selectPeriwinkle,
        selectTint: AppTheme.selectPeriwinkleTint,
      );
}
