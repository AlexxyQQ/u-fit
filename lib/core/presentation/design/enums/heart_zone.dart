import 'package:flutter/material.dart';

import '../tint_colors.dart';
import '../watch_colors.dart';

enum HeartZone {
  warmUp(0.6),
  fatBurn(0.7),
  aerobic(0.8),
  hard(0.9),
  maximum(1.0);

  const HeartZone(this.share);

  final double share;

  Color color(ColorScheme scheme) => switch (this) {
    warmUp => scheme.secondary,
    fatBurn => scheme.tertiary,
    aerobic => WatchColors.caution,
    hard => scheme.primary,
    maximum => TintColors.heart,
  };
}
