import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ultima_companion/features/health/domain/entities/health_day.dart';
import 'package:ultima_companion/features/health/presentation/enums/health_metric.dart';
import 'package:ultima_companion/features/health/presentation/enums/pressure_level.dart';
import 'package:ultima_companion/features/health/presentation/enums/stress_level.dart';

import '../../../../widget/helpers/test_app.dart';

void main() {
  setUpAll(loadTestTranslations);

  test('blood pressure follows the About you limits', () {
    PressureLevel level(int systolic, [int? diastolic]) =>
        PressureLevel.of(systolic: systolic, diastolic: diastolic);
    expect(level(119, 79), PressureLevel.normal);
    expect(level(120, 79), PressureLevel.raised);
    expect(level(129, 79), PressureLevel.raised);
    expect(level(130, 70), PressureLevel.high);
    expect(level(110, 80), PressureLevel.high);
    expect(level(125), PressureLevel.raised);
  });

  test('stress changes level at 35 and 65', () {
    expect(StressLevel.of(score: 34), StressLevel.low);
    expect(StressLevel.of(score: 35), StressLevel.medium);
    expect(StressLevel.of(score: 64), StressLevel.medium);
    expect(StressLevel.of(score: 65), StressLevel.high);
  });

  test('only the three wrist estimates are flagged as estimates', () {
    expect(HealthMetric.values.where((metric) => metric.estimate), [
      HealthMetric.spo2,
      HealthMetric.bp,
      HealthMetric.stress,
    ]);
    expect(HealthMetric.parse('bp'), HealthMetric.bp);
  });

  test('each estimate reads its own saved field', () {
    final day = HealthDay(
      date: DateTime(2026, 3, 11),
      oxygen: 97,
      systolic: 118,
      diastolic: 76,
      stressAverage: 42,
    );
    expect(HealthMetric.spo2.report.value(day: day), 97);
    expect(HealthMetric.bp.report.value(day: day), 118);
    expect(HealthMetric.stress.report.value(day: day), 42);
    expect(HealthMetric.spo2.report.show(value: 97, locale: 'en'), '97%');
    expect(
      HealthMetric.bp.report
          .breakdown(
            day: day,
            goal: null,
            locale: 'en',
            scheme: const ColorScheme.dark(),
          )
          .map((item) => item.value),
      ['118 mmHg', '76 mmHg'],
    );
  });
}
