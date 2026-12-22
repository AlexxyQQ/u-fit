import 'dart:math';

import 'package:flutter/rendering.dart';

class TickRingPainter extends CustomPainter {
  const TickRingPainter({
    required this.lit,
    required this.color,
    required this.track,
    required this.halo,
  });

  static const int marks = 60;

  final int lit;
  final Color color;
  final Color track;
  final Color halo;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..color = halo;
    for (final scale in const [0.99, 0.86, 0.73]) {
      canvas.drawCircle(center, radius * scale, ring);
    }
    final paint = Paint()..strokeWidth = radius * 0.026;
    for (var i = 0; i < marks; i++) {
      final angle = 2 * pi * i / marks - pi / 2;
      final direction = Offset(cos(angle), sin(angle));
      paint.color = i < lit ? color : track;
      canvas.drawLine(
        center + direction * (radius * (i < lit ? 0.88 : 0.91)),
        center + direction * radius,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(TickRingPainter oldDelegate) =>
      oldDelegate.lit != lit ||
      oldDelegate.color != color ||
      oldDelegate.track != track ||
      oldDelegate.halo != halo;
}
