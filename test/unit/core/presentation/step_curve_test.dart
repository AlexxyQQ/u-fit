import 'package:flutter_test/flutter_test.dart';
import 'package:ultima_companion/core/presentation/design/step_curve.dart';

void main() {
  test('moves in whole steps and lands on the end', () {
    const curve = StepCurve(steps: 4);

    expect([0.0, 0.2, 0.25, 0.6, 0.99, 1.0].map(curve.transform), [
      0.0,
      0.0,
      0.25,
      0.5,
      0.75,
      1.0,
    ]);
  });
}
