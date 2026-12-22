import 'dart:math';

import 'package:flutter/rendering.dart';

import '../design/app_motion.dart';
import 'hour_strike.dart';

class HourStrikePainter extends CustomPainter {
  const HourStrikePainter({required this.elapsed, required this.color});

  final Duration elapsed;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    canvas.translate(size.width / 2, size.height / 2);
    for (var hour = 0; hour < 12; hour++) {
      final since = elapsed - HourStrike.hourGap * hour;
      if (since <= Duration.zero) {
        continue;
      }
      final progress = AppMotion.detent.transform(
        min(1, since.inMicroseconds / AppMotion.strike.inMicroseconds),
      );
      final height = (hour % 3 == 0 ? 24 : 16) * (1.8 - 0.8 * progress);
      final distance = 112 - 30 * progress;
      canvas
        ..save()
        ..rotate(hour * pi / 6)
        ..drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(0, -distance),
              width: 6,
              height: height,
            ),
            const Radius.circular(3),
          ),
          paint..color = color.withValues(alpha: progress.clamp(0, 1)),
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(HourStrikePainter oldDelegate) =>
      oldDelegate.elapsed != elapsed || oldDelegate.color != color;
}
