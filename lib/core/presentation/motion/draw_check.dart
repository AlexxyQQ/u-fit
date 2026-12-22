import 'package:flutter/material.dart';

import '../design/app_motion.dart';
import 'draw_check_painter.dart';

class DrawCheck extends StatelessWidget {
  const DrawCheck({
    required this.color,
    this.size = 28,
    this.delay = const Duration(milliseconds: 250),
    super.key,
  });

  final Color color;
  final double size;
  final Duration delay;

  @override
  Widget build(BuildContext context) {
    final total = delay + AppMotion.check;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: AppMotion.reduced(context) ? 1 : 0, end: 1),
      duration: total,
      curve: Interval(
        delay.inMicroseconds / total.inMicroseconds,
        1,
        curve: Curves.easeOut,
      ),
      builder: (context, progress, _) => CustomPaint(
        size: Size.square(size),
        painter: DrawCheckPainter(progress: progress, color: color),
      ),
    );
  }
}
