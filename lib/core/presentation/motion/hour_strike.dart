import 'package:flutter/material.dart';

import '../design/app_motion.dart';
import 'draw_check.dart';
import 'hour_strike_painter.dart';

class HourStrike extends StatefulWidget {
  const HourStrike({super.key});

  static const Duration hourGap = Duration(milliseconds: 55);
  static const Duration faceDelay = Duration(milliseconds: 700);
  static const Duration checkDelay = Duration(milliseconds: 900);
  static const Duration total = Duration(milliseconds: 1400);

  @override
  State<HourStrike> createState() => _HourStrikeState();
}

class _HourStrikeState extends State<HourStrike>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: HourStrike.total,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppMotion.reduced(context)) {
      _controller.value = 1;
    } else if (_controller.isDismissed) {
      _controller.forward().ignore();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final face =
        HourStrike.faceDelay.inMicroseconds / HourStrike.total.inMicroseconds;
    return SizedBox.square(
      dimension: 250,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) => Transform.scale(
          scale:
              0.55 +
              0.45 *
                  Interval(
                    face,
                    1,
                    curve: AppMotion.wind,
                  ).transform(_controller.value),
          child: CustomPaint(
            painter: HourStrikePainter(
              elapsed: HourStrike.total * _controller.value,
              color: scheme.primary,
            ),
            child: child,
          ),
        ),
        child: Center(
          child: Container(
            width: 110,
            height: 110,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: scheme.tertiary,
              shape: BoxShape.circle,
            ),
            child: DrawCheck(
              color: scheme.onTertiary,
              size: 56,
              delay: HourStrike.checkDelay,
            ),
          ),
        ),
      ),
    );
  }
}
