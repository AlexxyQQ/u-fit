import 'package:flutter/material.dart';

import '../design/app_motion.dart';
import 'activity_ring_painter.dart';

class ActivityRing extends StatelessWidget {
  const ActivityRing({
    required this.progress,
    required this.color,
    this.size = 104,
    this.stroke = 10,
    this.child,
    super.key,
  });

  final double progress;
  final Color color;
  final double size;
  final double stroke;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final end = progress.clamp(0.0, 1.0);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: AppMotion.reduced(context) ? end : 0, end: end),
      duration: AppMotion.fill,
      curve: AppMotion.tick,
      builder: (context, value, child) => CustomPaint(
        size: Size.square(size),
        painter: ActivityRingPainter(
          progress: value,
          color: color,
          stroke: stroke,
        ),
        child: SizedBox.square(
          dimension: size,
          child: Center(child: child),
        ),
      ),
      child: child,
    );
  }
}
