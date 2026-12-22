import 'package:flutter/rendering.dart';

class DrawCheckPainter extends CustomPainter {
  const DrawCheckPainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.width / 24;
    final tick = Path()
      ..moveTo(5 * unit, 13 * unit)
      ..lineTo(9 * unit, 17 * unit)
      ..lineTo(19 * unit, 7 * unit);
    final metric = tick.computeMetrics().first;
    canvas.drawPath(
      metric.extractPath(0, metric.length * progress),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3 * unit
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(DrawCheckPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}
