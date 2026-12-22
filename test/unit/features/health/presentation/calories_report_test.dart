import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ultima_companion/features/health/domain/entities/health_day.dart';
import 'package:ultima_companion/features/health/presentation/bloc/health_report_cubit.dart';
import 'package:ultima_companion/features/health/presentation/enums/health_metric.dart';
import 'package:ultima_companion/features/health/presentation/reports/calories_report.dart';

import '../../../../widget/helpers/test_app.dart';

void main() {
  const calories = CaloriesReport();

  setUpAll(loadTestTranslations);

  final state = HealthReportState(
    metric: HealthMetric.calories,
    today: DateTime(2026, 3, 11),
    calorieGoal: 500,
  );
  final day = HealthDay(
    date: DateTime(2026, 3, 11),
    steps: 8420,
    distanceMeters: 6100,
    calories: 412,
  );

  test('reads the saved calories and shows them in kcal', () {
    expect(calories.value(day: day), 412);
    expect(calories.show(value: 1412, locale: 'en'), '1,412 kcal');
  });

  test('breaks a day down into steps, distance and share of goal', () {
    final items = calories.breakdown(
      day: day,
      goal: 500,
      locale: 'en',
      scheme: const ColorScheme.dark(),
    );
    expect(items.map((item) => item.value), ['8,420', '6.10 km', '82%']);
  });

  test('uses the calorie goal and counts what is left', () {
    expect(calories.goal(state: state), 500);
    expect(calories.ringLabel(goal: 500, locale: 'en'), 'of 500 kcal');
    expect(calories.ringLabel(goal: 1200, locale: 'en'), 'of 1200 kcal');
    String left(int goal) => calories
        .heroStats(
          day: day,
          goal: goal,
          locale: 'en',
          scheme: const ColorScheme.dark(),
        )
        .last
        .value;
    expect(left(500), '88');
    expect(left(412), 'Goal met');
  });

  test('has no goal before the watch reports one', () {
    expect(
      calories.goal(
        state: HealthReportState(
          metric: HealthMetric.calories,
          today: DateTime(2026, 3, 11),
        ),
      ),
      isNull,
    );
  });

  test('labels the axis with the plain number', () {
    expect(calories.axis(value: 1200, locale: 'en'), '1200');
  });

  test('scale runs from zero to the top rounded up to 200', () {
    expect(calories.scale(values: [412, 380], goal: 500), (0, 600));
    expect(calories.scale(values: [731], goal: 500), (0, 800));
    expect(calories.scale(values: []), (0, 200));
  });
}
