import 'dart:math';

import 'package:flutter/material.dart';

class DashedRingPainter extends CustomPainter {
  const DashedRingPainter({required this.color, required this.width});

  static const int dashes = 24;

  final Color color;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width;
    final rect = (Offset.zero & size).deflate(width / 2);
    for (var i = 0; i < dashes; i++) {
      canvas.drawArc(rect, i * 2 * pi / dashes, pi / dashes, false, paint);
    }
  }

  @override
  bool shouldRepaint(DashedRingPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.width != width;
}
