import 'dart:math' as math;

import 'package:flutter/material.dart';

class ReportGaugePainter extends CustomPainter {
  const ReportGaugePainter({
    required this.score,
    required this.arcs,
    required this.needle,
    required this.rim,
  });

  static const double width = 200;
  static const double height = 114;
  static const double radius = 80;
  static const double stroke = 14;
  static const Offset center = Offset(100, 100);

  final int score;
  final List<(int, int, Color)> arcs;
  final Color needle;
  final Color rim;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / width);
    const rect = Rect.fromLTWH(20, 20, 160, 160);
    for (final (from, to, color) in arcs) {
      canvas.drawArc(
        rect,
        math.pi * (from / 100 - 1),
        math.pi * (to - from) / 100,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..color = color,
      );
    }
    final angle = math.pi * (score.clamp(0, 100) / 100 - 1);
    final at = center + Offset(math.cos(angle), math.sin(angle)) * radius;
    canvas
      ..drawCircle(at, 9, Paint()..color = needle)
      ..drawCircle(
        at,
        9,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = rim,
      );
  }

  @override
  bool shouldRepaint(ReportGaugePainter old) =>
      old.score != score ||
      old.needle != needle ||
      old.rim != rim ||
      old.arcs != arcs;
}
