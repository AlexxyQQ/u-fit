import 'dart:math';

import 'package:flutter/rendering.dart';

class LiveDialPainter extends CustomPainter {
  const LiveDialPainter({
    required this.seconds,
    required this.ring,
    required this.hand,
  });

  static const double view = 120;
  static const double radius = 54;
  static const double tickStroke = 6;
  static const double tickLength = 1.2;
  static const double handRadius = 4.5;
  static const int ticks = 60;
  static const double degrees = 6;

  final int seconds;
  final Color ring;
  final Color hand;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = min(size.width, size.height) / view;
    if (scale <= 0) {
      return;
    }
    final center = size.center(Offset.zero);
    final tick = Paint()
      ..color = ring
      ..style = PaintingStyle.stroke
      ..strokeWidth = tickStroke * scale;
    final bounds = Rect.fromCircle(center: center, radius: radius * scale);
    for (var index = 0; index < ticks; index++) {
      canvas.drawArc(
        bounds,
        index * 2 * pi / ticks,
        tickLength / radius,
        false,
        tick,
      );
    }
    final angle = (seconds * degrees - 90) * pi / 180;
    canvas.drawCircle(
      center + Offset(cos(angle), sin(angle)) * radius * scale,
      handRadius * scale,
      Paint()..color = hand,
    );
  }

  @override
  bool shouldRepaint(LiveDialPainter oldDelegate) =>
      oldDelegate.seconds != seconds ||
      oldDelegate.ring != ring ||
      oldDelegate.hand != hand;
}
