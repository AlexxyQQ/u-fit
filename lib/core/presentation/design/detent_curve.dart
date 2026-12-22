import 'package:flutter/animation.dart';

class DetentCurve extends Curve {
  const DetentCurve();

  static const List<(double, double)> _points = [
    (0, 0),
    (0.18, 0.55),
    (0.32, 0.86),
    (0.44, 0.84),
    (0.62, 1.09),
    (0.78, 0.97),
    (0.90, 1.015),
    (1, 1),
  ];

  @override
  double transformInternal(double t) {
    final end = _points.indexWhere((point) => point.$1 >= t);
    final (fromT, fromValue) = _points[end - 1];
    final (toT, toValue) = _points[end];
    return fromValue + (toValue - fromValue) * (t - fromT) / (toT - fromT);
  }
}
