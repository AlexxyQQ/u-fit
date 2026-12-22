import 'dart:math';

import 'package:flutter/rendering.dart';

class ActivityRingPainter extends CustomPainter {
  const ActivityRingPainter({
    required this.progress,
    required this.color,
    required this.stroke,
  });

  final double progress;
  final Color color;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = (Offset.zero & size).deflate(stroke / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      bounds,
      0,
      2 * pi,
      false,
      paint..color = color.withValues(alpha: 0.18),
    );
    if (progress > 0) {
      canvas.drawArc(
        bounds,
        -pi / 2,
        2 * pi * progress,
        false,
        paint..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(ActivityRingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.color != color ||
      oldDelegate.stroke != stroke;
}
