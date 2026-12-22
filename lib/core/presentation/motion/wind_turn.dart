import 'dart:math';

import 'package:flutter/widgets.dart';

import '../design/app_motion.dart';

class WindTurn extends StatefulWidget {
  const WindTurn({required this.trigger, required this.child, super.key});

  final Object? trigger;
  final Widget child;

  @override
  State<WindTurn> createState() => _WindTurnState();
}

class _WindTurnState extends State<WindTurn>
    with SingleTickerProviderStateMixin {
  static final Animatable<double> _angle = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 0, end: -16), weight: 22),
    TweenSequenceItem(tween: Tween(begin: -16, end: 9), weight: 36),
    TweenSequenceItem(tween: Tween(begin: 9, end: -3), weight: 22),
    TweenSequenceItem(tween: Tween(begin: -3, end: 0), weight: 20),
  ]);
  static final Animatable<double> _scale = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 1, end: 0.95), weight: 22),
    TweenSequenceItem(tween: Tween(begin: 0.95, end: 1.04), weight: 36),
    TweenSequenceItem(tween: Tween(begin: 1.04, end: 1), weight: 22),
    TweenSequenceItem(tween: ConstantTween(1), weight: 20),
  ]);

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.turn,
    value: 1,
  );

  @override
  void didUpdateWidget(WindTurn oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.trigger != widget.trigger && !AppMotion.reduced(context)) {
      _controller.forward(from: 0).ignore();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    builder: (context, child) => Transform.rotate(
      angle: _angle.evaluate(_controller) * pi / 180,
      child: Transform.scale(scale: _scale.evaluate(_controller), child: child),
    ),
    child: widget.child,
  );
}
