import 'dart:math';

import 'package:flutter/material.dart';

abstract final class SeedPalette {
  static const Color ink = Color(0xFF14100E);

  static double contrast(Color a, Color b) {
    final first = a.computeLuminance();
    final second = b.computeLuminance();
    return (max(first, second) + 0.05) / (min(first, second) + 0.05);
  }

  static Color reach({
    required Color from,
    required Color toward,
    required Color against,
    double ratio = 4.5,
  }) {
    for (var step = 0; step <= 25; step++) {
      final color = Color.lerp(from, toward, step / 25)!;
      if (contrast(color, against) >= ratio) {
        return color;
      }
    }
    return toward;
  }

  static Color away({required Color background}) =>
      background.computeLuminance() < 0.5 ? Colors.white : Colors.black;

  static Color accent({required Color seed, required Color background}) =>
      reach(
        from: seed,
        toward: away(background: background),
        against: background,
      );

  static Color fill({required Color seed, required Color background}) => reach(
    from: contrast(seed, ink) >= 7
        ? seed
        : reach(from: seed, toward: Colors.black, against: Colors.white),
    toward: away(background: background),
    against: background,
    ratio: 1.5,
  );

  static Color label({required Color on}) =>
      contrast(on, Colors.white) >= 4.5 ? Colors.white : ink;
}
