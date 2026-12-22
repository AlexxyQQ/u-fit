import 'dart:math';

import 'package:flutter/material.dart';

class WorkoutHeartKey extends StatelessWidget {
  const WorkoutHeartKey({
    required this.value,
    required this.label,
    this.diamond = false,
    super.key,
  });

  static const double markSize = 10;

  final int value;
  final String label;
  final bool diamond;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 5,
      children: [
        Transform.rotate(
          angle: diamond ? pi / 4 : 0,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: scheme.onSurface,
              borderRadius: BorderRadius.circular(diamond ? 2 : markSize),
            ),
            child: const SizedBox.square(dimension: markSize),
          ),
        ),
        Flexible(
          child: Text.rich(
            TextSpan(
              text: '$value',
              style: theme.textTheme.titleSmall?.copyWith(
                fontSize: 15,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
              children: [
                TextSpan(
                  text: ' $label',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
