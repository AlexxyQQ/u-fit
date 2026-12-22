import 'package:flutter/material.dart';

import '../../../../core/presentation/design/tint_colors.dart';

enum WorkoutTint {
  time,
  distance,
  pace,
  steps,
  calories;

  Color color(ColorScheme s) => switch (this) {
    time => s.secondary,
    distance => s.tertiary,
    pace || steps => s.primary,
    calories => TintColors.calories,
  };
}
