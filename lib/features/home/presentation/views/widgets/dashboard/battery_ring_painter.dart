import 'dart:math';

import 'package:flutter/rendering.dart';

/// `.batt-ring`: flat-ended conic fill from the top over a hairline track.
class BatteryRingPainter extends CustomPainter {
  const BatteryRingPainter({
    required this.level,
    required this.color,
    required this.track,
  });

  final double level;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 4.0;
    final bounds = (Offset.zero & size).deflate(stroke / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas
      ..drawArc(bounds, 0, 2 * pi, false, paint..color = track)
      ..drawArc(bounds, -pi / 2, 2 * pi * level, false, paint..color = color);
  }

  @override
  bool shouldRepaint(BatteryRingPainter oldDelegate) =>
      oldDelegate.level != level ||
      oldDelegate.color != color ||
      oldDelegate.track != track;
}
