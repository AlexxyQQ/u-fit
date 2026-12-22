import 'package:flutter/material.dart';

import '../../core/presentation/design/app_radius.dart';
import '../../core/presentation/design/app_spacing.dart';
import '../../core/presentation/design/enums/seed_preset.dart';
import '../../core/presentation/motion/spark_splash_factory.dart';
import '../../core/presentation/widgets/ringed_thumb_shape.dart';
import 'seed_palette.dart';

abstract final class AppTheme {
  static const String bodyFont = 'Inter';
  static const String displayFont = 'SpaceGrotesk';

  static ThemeData get light => buildTheme(brightness: Brightness.light);
  static ThemeData get dark => buildTheme(brightness: Brightness.dark);

  static ColorScheme buildScheme({
    required Brightness brightness,
    required Color seed,
  }) {
    final isDark = brightness == Brightness.dark;
    final surface = Color(isDark ? 0xFF0B0B0E : 0xFFFAF9F6);
    final card = Color(isDark ? 0xFF1C1C22 : 0xFFFFFFFF);
    final recess = Color(isDark ? 0xFF222228 : 0xFFF2F2F5);
    final accent = SeedPalette.accent(seed: seed, background: recess);
    final fill = SeedPalette.fill(seed: seed, background: surface);
    return ColorScheme.fromSeed(
      seedColor: seed,
      brightness: brightness,
      dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
    ).copyWith(
      primary: accent,
      onPrimary: SeedPalette.label(on: accent),
      primaryContainer: fill,
      onPrimaryContainer: SeedPalette.label(on: fill),
      secondary: Color(isDark ? 0xFF3B82F6 : 0xFF2563EB),
      onSecondary: isDark ? SeedPalette.ink : Colors.white,
      tertiary: Color(isDark ? 0xFF10D48E : 0xFF047857),
      onTertiary: isDark ? SeedPalette.ink : Colors.white,
      surface: surface,
      surfaceContainerLowest: surface,
      surfaceContainerLow: card,
      surfaceContainer: card,
      surfaceContainerHigh: recess,
      surfaceContainerHighest: recess,
      onSurface: Color(isDark ? 0xFFF5F5F7 : 0xFF111216),
      onSurfaceVariant: Color(isDark ? 0xFFA1A1AA : 0xFF5A5D66),
      outline: Color(isDark ? 0xFF6E6E78 : 0xFF82858E),
      outlineVariant: Color(isDark ? 0xFF313137 : 0xFFE4E4E8),
    );
  }

  static TextStyle weighted({
    required TextStyle style,
    required FontWeight weight,
    String? family,
  }) => style.copyWith(
    fontFamily: family,
    fontWeight: weight,
    fontVariations: [FontVariation('wght', weight.value.toDouble())],
  );

  static ThemeData buildTheme({required Brightness brightness, Color? seed}) {
    final scheme = buildScheme(
      brightness: brightness,
      seed: seed ?? Color(SeedPreset.orange.argb),
    );
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: bodyFont,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      splashFactory: const SparkSplashFactory(),
      splashColor: scheme.primary,
    );
    TextStyle display(TextStyle style, {double spacing = 0}) => weighted(
      style: style.copyWith(letterSpacing: spacing),
      weight: FontWeight.w700,
      family: displayFont,
    );
    TextStyle sized(
      TextStyle style, {
      required double size,
      FontWeight weight = FontWeight.w400,
      double height = 1.4,
    }) => weighted(
      style: style.copyWith(fontSize: size, height: height, letterSpacing: 0),
      weight: weight,
    );
    final text = base.textTheme;
    final textTheme = text.copyWith(
      displayLarge: display(text.displayLarge!),
      displayMedium: display(text.displayMedium!),
      displaySmall: display(text.displaySmall!),
      headlineLarge: display(text.headlineLarge!),
      headlineMedium: display(
        text.headlineMedium!.copyWith(fontSize: 27, height: 1.12),
        spacing: -0.8,
      ),
      headlineSmall: display(text.headlineSmall!),
      titleLarge: display(text.titleLarge!),
      titleMedium: weighted(
        style: text.titleMedium!.copyWith(letterSpacing: 0),
        weight: FontWeight.w600,
      ),
      bodyLarge: text.bodyLarge!.copyWith(letterSpacing: 0),
      titleSmall: sized(text.titleSmall!, size: 13, weight: FontWeight.w700),
      bodyMedium: sized(text.bodyMedium!, size: 13.5, height: 1.45),
      bodySmall: sized(text.bodySmall!, size: 11.5),
      labelLarge: sized(text.labelLarge!, size: 13.5, weight: FontWeight.w700),
      labelMedium: sized(text.labelMedium!, size: 12, weight: FontWeight.w600),
      labelSmall: sized(text.labelSmall!, size: 11),
    );
    const buttonSize = Size(64, 46);
    return base.copyWith(
      textTheme: textTheme,
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        scrolledUnderElevation: 0,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.primaryContainer,
          foregroundColor: scheme.onPrimaryContainer,
          minimumSize: buttonSize,
          shape: const StadiumBorder(),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: scheme.surfaceContainer,
          foregroundColor: scheme.onSurface,
          minimumSize: buttonSize,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          shape: const StadiumBorder(),
          side: BorderSide(color: scheme.outlineVariant),
          textStyle: textTheme.labelMedium,
        ),
      ),
      sliderTheme: SliderThemeData(
        trackHeight: 6,
        activeTrackColor: scheme.primary,
        inactiveTrackColor: scheme.outlineVariant,
        thumbShape: const RingedThumbShape(),
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
        tickMarkShape: SliderTickMarkShape.noTickMark,
      ),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainer,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.surfaceContainerHighest,
        contentTextStyle: weighted(
          style: base.textTheme.labelLarge!.copyWith(color: scheme.onSurface),
          weight: FontWeight.w600,
        ),
        actionTextColor: scheme.primary,
        actionBackgroundColor: scheme.primary.withValues(alpha: 0.14),
        elevation: 6,
        insetPadding: const EdgeInsets.fromLTRB(14, 0, 14, AppSpacing.md),
        shape: StadiumBorder(side: BorderSide(color: scheme.outlineVariant)),
      ),
    );
  }
}
