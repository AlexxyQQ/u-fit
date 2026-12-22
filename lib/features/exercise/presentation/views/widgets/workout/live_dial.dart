import 'package:flutter/material.dart';

import 'live_dial_painter.dart';
import 'live_time.dart';

class LiveDial extends StatelessWidget {
  const LiveDial({required this.seconds, required this.paused, super.key});

  static const double minHeight = 130;
  static const double timeSize = 36;
  static const double tickOpacity = 0.4;

  final int seconds;
  final bool paused;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Expanded(
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: minHeight),
        child: Stack(
          key: const Key('live_workout_dial'),
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: ExcludeSemantics(
                child: CustomPaint(
                  painter: LiveDialPainter(
                    seconds: seconds,
                    ring: scheme.onSurfaceVariant.withValues(
                      alpha: tickOpacity,
                    ),
                    hand: scheme.primary,
                  ),
                ),
              ),
            ),
            LiveTime(seconds: seconds, size: timeSize, paused: paused),
          ],
        ),
      ),
    );
  }
}
