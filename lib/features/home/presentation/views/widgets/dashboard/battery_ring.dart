import 'package:flutter/material.dart';

import 'battery_ring_painter.dart';

class BatteryRing extends StatelessWidget {
  const BatteryRing({required this.level, super.key});

  final double level;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: CustomPaint(
        size: const Size.square(18),
        painter: BatteryRingPainter(
          level: level.clamp(0, 1),
          color: scheme.tertiary,
          track: scheme.outlineVariant,
        ),
      ),
    );
  }
}
