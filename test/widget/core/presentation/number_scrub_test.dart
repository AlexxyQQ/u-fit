// ignore_for_file: avoid_hardcoded_strings_in_widgets
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ultima_companion/core/presentation/widgets/number_scrub.dart';

void main() {
  testWidgets('a typed negative value keeps its sign', (tester) async {
    final values = <int>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Material(
          child: NumberScrub(
            identifier: 'x',
            label: 'X',
            value: 0,
            min: -100,
            max: 100,
            majorTick: 50,
            onChanged: values.add,
          ),
        ),
      ),
    );

    await tester.enterText(find.byKey(const Key('x_field')), '-20');

    expect(values.last, -20);
  });

  testWidgets('fits a narrow card at double text size', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: Material(
            child: Center(
              child: SizedBox(
                width: 280,
                child: NumberScrub(
                  identifier: 'steps',
                  label: 'Step goal',
                  unit: 'steps',
                  value: 8000,
                  min: 1000,
                  max: 30000,
                  step: 500,
                  majorTick: 5000,
                  onChanged: (_) {},
                ),
              ),
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });
}
