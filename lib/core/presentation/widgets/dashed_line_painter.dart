import 'dart:math' as math;

import 'package:flutter/rendering.dart';

class DashedLinePainter extends CustomPainter {
  const DashedLinePainter({required this.color, required this.arrow});

  final Color color;
  final bool arrow;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final y = size.height / 2;
    final end = arrow ? size.width - 7 : size.width;
    for (var x = 0.0; x < end; x += 9) {
      canvas.drawRect(
        Rect.fromLTRB(x, y - 1, math.min(x + 5, end), y + 1),
        paint,
      );
    }
    if (arrow) {
      canvas.drawPath(
        Path()
          ..moveTo(size.width - 7, y - 5)
          ..lineTo(size.width, y)
          ..lineTo(size.width - 7, y + 5)
          ..close(),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(DashedLinePainter oldDelegate) =>
      color != oldDelegate.color || arrow != oldDelegate.arrow;
}
