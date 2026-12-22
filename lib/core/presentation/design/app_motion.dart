import 'package:flutter/widgets.dart';

import 'detent_curve.dart';
import 'step_curve.dart';

abstract final class AppMotion {
  static const Duration instant = Duration(milliseconds: 100);
  static const Duration screen = Duration(milliseconds: 140);
  static const Duration fast = Duration(milliseconds: 180);
  static const Duration strike = Duration(milliseconds: 220);
  static const Duration sheet = Duration(milliseconds: 260);
  static const Duration base = Duration(milliseconds: 280);
  static const Duration spark = Duration(milliseconds: 440);
  static const Duration check = Duration(milliseconds: 500);
  static const Duration slow = Duration(milliseconds: 520);
  static const Duration notch = Duration(milliseconds: 460);
  static const Duration arc = Duration(milliseconds: 640);
  static const Duration stagger = Duration(milliseconds: 60);
  static const Duration sweep = Duration(milliseconds: 720);
  static const Duration turn = Duration(milliseconds: 760);
  static const Duration fill = Duration(milliseconds: 900);
  static const Duration beat = Duration(milliseconds: 1150);
  static const Duration scanStep = Duration(milliseconds: 200);
  static const Duration spin = Duration(milliseconds: 700);
  static const Duration breathe = Duration(milliseconds: 4200);
  static const Duration sonar = Duration(milliseconds: 1100);
  static const Duration sonarLag = Duration(milliseconds: 180);

  static const Curve detent = DetentCurve();
  static const Curve wind = Cubic(0.55, -0.45, 0.25, 1.45);
  static const Curve swing = Cubic(0.2, 1.25, 0.35, 1);
  static const Curve smooth = Cubic(0.22, 1, 0.36, 1);
  static const Curve tick = StepCurve(steps: 14);
  static const Curve spinStep = StepCurve(steps: 12);
  static const Curve ping = Cubic(0.16, 1, 0.3, 1);

  static bool reduced(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context) ||
      View.of(context).platformDispatcher.accessibilityFeatures.reduceMotion;
}
