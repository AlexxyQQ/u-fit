import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/health_records.dart';
import 'package:ultima_companion/features/health/domain/entities/health_day.dart';
import 'package:ultima_companion/features/health/presentation/bloc/health_report_cubit.dart';
import 'package:ultima_companion/features/health/presentation/enums/health_metric.dart';
import 'package:ultima_companion/features/health/presentation/enums/report_style.dart';
import 'package:ultima_companion/features/health/presentation/reports/heart_report.dart';
import 'package:ultima_companion/features/health/presentation/reports/steps_report.dart';

import '../../../../widget/helpers/test_app.dart';

void main() {
  const steps = StepsReport();

  setUpAll(loadTestTranslations);

  group('scale', () {
    test('bars start at zero and include the goal, rounded up to the tick', () {
      expect(steps.scale(values: [5000], goal: 10000), (0, 10000));
      expect(steps.scale(values: [11230, 5000], goal: 10000), (0, 12000));
      expect(steps.scale(values: [3100], goal: 2500), (0, 4000));
    });

    test('bars without a goal fit the values', () {
      expect(steps.scale(values: [5120, 8420]), (0, 10000));
    });

    test('bars with nothing read keep one tick', () {
      expect(steps.scale(values: []), (0, 2000));
    });

    test('lines use the fixed domain widened by the values', () {
      const heart = HeartReport();
      expect(heart.style, ReportStyle.line);
      expect(heart.scale(values: [70, 130]), (40, 130));
      expect(heart.scale(values: [30, 100]), (30, 120));
      expect(heart.scale(values: []), (40, 120));
    });
  });

  group('steps report', () {
    final state = HealthReportState(
      metric: HealthMetric.steps,
      today: DateTime(2026, 3, 11),
      stepGoal: 8000,
    );
    final day = HealthDay(
      date: DateTime(2026, 3, 11),
      steps: 8420,
      distanceMeters: 6100,
      calories: 412,
    );

    test('reads the saved steps and the step goal', () {
      expect(steps.value(day: day), 8420);
      expect(steps.goal(state: state), 8000);
      expect(steps.tick, 2000);
      expect(steps.style, ReportStyle.bars);
    });

    test('shows grouped numbers and dashes what was never read', () {
      expect(steps.show(value: 8420, locale: 'en'), '8,420');
      final items = steps.breakdown(
        day: HealthDay(date: DateTime(2026, 3, 11), steps: 10),
        goal: null,
        locale: 'en',
        scheme: const ColorScheme.dark(),
      );
      expect(items.map((item) => item.value), ['10', '—', '—']);
    });

    test('shows active energy in kcal beside the distance', () {
      final items = steps.heroStats(
        day: day,
        goal: 10000,
        locale: 'en',
        scheme: const ColorScheme.dark(),
      );
      expect(items.map((item) => item.value), ['6.10 km', '412 kcal', '1,580']);
    });

    test('shows no goal when the watch never reported one', () {
      expect(
        steps.goal(
          state: HealthReportState(
            metric: HealthMetric.steps,
            today: DateTime(2026, 3, 11),
          ),
        ),
        isNull,
      );
    });
  });

  group('heart report', () {
    const heart = HeartReport();
    HealthReportState stateFor({int? age}) => HealthReportState(
      metric: HealthMetric.heart,
      today: DateTime(2026, 3, 11),
      age: age,
    );
    final day = HealthDay(
      date: DateTime(2026, 3, 11),
      heartLow: 52,
      heartAverage: 71,
      heartHigh: 128,
    );

    test('plots the average and shows it in bpm', () {
      expect(heart.value(day: day), 71);
      expect(heart.show(value: 71, locale: 'en'), '71 bpm');
      expect(heart.axis(value: 80, locale: 'en'), '80');
    });

    test('breaks a day into low, average and high', () {
      final items = heart.breakdown(
        day: day,
        goal: null,
        locale: 'en',
        scheme: const ColorScheme.dark(),
      );
      expect(items.map((item) => item.value), ['52 bpm', '71 bpm', '128 bpm']);
    });

    test('shades the resting range only for adults', () {
      expect(heart.band(state: stateFor(age: 18)), (60, 100));
      expect(heart.band(state: stateFor(age: 17)), isNull);
      expect(heart.band(state: stateFor()), isNull);
      expect(heart.bandText(locale: 'en'), '60–100');
    });

    test('widens the scale by the readings', () {
      expect(heart.scale(values: [52, 128]), (40, 128));
    });

    test('has a maximum heart rate only for a known, sane age', () {
      expect(stateFor(age: 30).maxHeartRate, 190);
      expect(stateFor().maxHeartRate, isNull);
      expect(stateFor(age: 200).maxHeartRate, isNull);
    });
  });

  group('readings', () {
    final spot = SpotReading(time: DateTime(2026, 3, 11, 8), value: 70);
    final day = HealthDay(
      date: DateTime(2026, 3, 11),
      heartReadings: [spot],
      oxygenReadings: [spot, spot],
      pressureReadings: [spot, spot, spot],
      stressReadings: [spot, spot, spot, spot],
    );

    test('each intraday report returns its own list', () {
      expect(HealthMetric.heart.report.readings(day: day), hasLength(1));
      expect(HealthMetric.spo2.report.readings(day: day), hasLength(2));
      expect(HealthMetric.bp.report.readings(day: day), hasLength(3));
      expect(HealthMetric.stress.report.readings(day: day), hasLength(4));
    });

    test('steps, calories and sleep have none', () {
      for (final metric in [
        HealthMetric.steps,
        HealthMetric.calories,
        HealthMetric.sleep,
      ]) {
        expect(metric.report.readings(day: day), isEmpty);
      }
    });
  });
}
