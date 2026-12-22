import 'package:flutter/animation.dart';

class StepCurve extends Curve {
  const StepCurve({required this.steps}) : assert(steps > 0);

  final int steps;

  @override
  double transformInternal(double t) => (t * steps).floor() / steps;
}
