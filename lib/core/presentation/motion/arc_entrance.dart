import 'dart:math';

import 'package:flutter/widgets.dart';

import '../design/app_motion.dart';

class ArcEntrance extends StatelessWidget {
  const ArcEntrance({
    required this.child,
    this.order = 0,
    this.backward = false,
    super.key,
  });

  final Widget child;
  final int order;
  final bool backward;

  @override
  Widget build(BuildContext context) {
    if (AppMotion.reduced(context)) {
      return child;
    }
    final delay = AppMotion.stagger * order;
    final total = AppMotion.arc + delay;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: total,
      curve: Interval(
        delay.inMicroseconds / total.inMicroseconds,
        1,
        curve: AppMotion.swing,
      ),
      builder: (context, value, child) => Opacity(
        opacity: value.clamp(0, 1),
        child: Transform.rotate(
          angle: (1 - value) * (backward ? -16 : 16) * pi / 180,
          alignment: Alignment.topCenter,
          origin: const Offset(0, 640),
          child: child,
        ),
      ),
      child: child,
    );
  }
}
