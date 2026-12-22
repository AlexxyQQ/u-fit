import 'dart:math';

import 'package:flutter/widgets.dart';

import '../design/app_motion.dart';

class Notch extends StatelessWidget {
  const Notch({required this.active, required this.child, super.key});

  final bool active;
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    key: ValueKey(active),
    tween: Tween(begin: active && !AppMotion.reduced(context) ? 0 : 1, end: 1),
    duration: AppMotion.notch,
    curve: AppMotion.detent,
    builder: (context, value, child) => Transform.rotate(
      angle: (1 - value) * -70 * pi / 180,
      child: Transform.scale(scale: 0.72 + 0.28 * value, child: child),
    ),
    child: child,
  );
}
