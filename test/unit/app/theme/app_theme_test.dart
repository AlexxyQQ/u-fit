import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ultima_companion/app/theme/app_theme.dart';
import 'package:ultima_companion/app/theme/seed_palette.dart';
import 'package:ultima_companion/core/presentation/presentation_exports.dart';

void main() {
  final seeds = [
    0xFF000000,
    0xFFFFFFFF,
    0xFFFFFF00,
    0xFF0000FF,
    0xFF808080,
    0xFFFF0000,
    for (final preset in SeedPreset.values) preset.argb,
  ];

  test('every seed gives readable pairs in light and dark', () {
    for (final seed in seeds) {
      for (final brightness in Brightness.values) {
        final scheme = AppTheme.buildScheme(
          brightness: brightness,
          seed: Color(seed),
        );
        final pairs = {
          'primary on surface': (scheme.primary, scheme.surface),
          'primary on recess': (scheme.primary, scheme.surfaceContainerHighest),
          'label on primary': (scheme.onPrimary, scheme.primary),
          'label on fill': (scheme.onPrimaryContainer, scheme.primaryContainer),
          'success on card': (scheme.tertiary, scheme.surfaceContainer),
          'muted text on recess': (
            scheme.onSurfaceVariant,
            scheme.surfaceContainerHighest,
          ),
        };
        for (final MapEntry(:key, value: (front, back)) in pairs.entries) {
          expect(
            SeedPalette.contrast(front, back),
            greaterThanOrEqualTo(4.5),
            reason: '$key, seed ${seed.toRadixString(16)}, ${brightness.name}',
          );
        }
      }
    }
  });

  test('the detent curve starts at 0, overshoots and lands on 1', () {
    expect(AppMotion.detent.transform(0), 0);
    expect(AppMotion.detent.transform(0.62), closeTo(1.09, 0.001));
    expect(AppMotion.detent.transform(1), 1);
  });
}
