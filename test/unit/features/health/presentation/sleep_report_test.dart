import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ultima_companion/core/presentation/design/tint_colors.dart';
import 'package:ultima_companion/features/health/domain/entities/health_day.dart';
import 'package:ultima_companion/features/health/presentation/bloc/health_report_cubit.dart';
import 'package:ultima_companion/features/health/presentation/enums/health_metric.dart';
import 'package:ultima_companion/features/health/presentation/enums/report_style.dart';
import 'package:ultima_companion/features/health/presentation/reports/sleep_report.dart';

import '../../../../widget/helpers/test_app.dart';

void main() {
  const sleep = SleepReport();
  final day = HealthDay(
    date: DateTime(2026, 3, 11),
    deepMinutes: 75,
    lightMinutes: 240,
    remMinutes: 117,
  );

  HealthReportState stateFor({int? age}) => HealthReportState(
    metric: HealthMetric.sleep,
    today: DateTime(2026, 3, 11),
    age: age,
  );

  setUpAll(loadTestTranslations);

  test('totals the stages and shows hours and minutes', () {
    expect(sleep.style, ReportStyle.bars);
    expect(sleep.value(day: day), 432);
    expect(sleep.show(value: 432, locale: 'en'), '7 h 12 m');
    expect(sleep.value(day: HealthDay(date: DateTime(2026, 3, 11))), isNull);
  });

  test('breaks a night down by stage', () {
    final items = sleep.breakdown(
      day: day,
      goal: 420,
      locale: 'en',
      scheme: const ColorScheme.dark(),
    );
    expect(items.map((item) => '${item.label} ${item.value}'), [
      'Deep 1 h 15 m',
      'Light 4 h 0 m',
      'REM 1 h 57 m',
    ]);
  });

  test('needs more sleep when younger', () {
    expect(sleep.goal(state: stateFor()), 420);
    expect(sleep.goal(state: stateFor(age: 12)), 540);
    expect(sleep.goal(state: stateFor(age: 13)), 480);
    expect(sleep.goal(state: stateFor(age: 17)), 480);
    expect(sleep.goal(state: stateFor(age: 18)), 420);
    expect(sleep.goal(state: stateFor(age: 30)), 420);
    expect(sleep.goalText(goal: 420, locale: 'en'), '7 h');
  });

  test('labels the axis in hours', () {
    expect(sleep.axis(value: 240, locale: 'en'), '4 h');
    expect(sleep.axis(value: 0, locale: 'en'), '0 h');
  });

  test('sizes the stage bar by minutes in the stage colours', () {
    final stages = sleep.stages(day: day, locale: 'en');
    expect(stages?.map((stage) => stage.$2), [75, 240, 117]);
    expect(stages?.map((stage) => stage.$3), [
      TintColors.deep,
      TintColors.light,
      TintColors.rem,
    ]);
    expect(stages?.first.$1, 'Deep 1 h 15 m');
    expect(
      sleep.stages(
        day: HealthDay(date: day.date),
        locale: 'en',
      ),
      isNull,
    );
  });

  test('scales bars to the goal in two hour ticks', () {
    expect(sleep.scale(values: [432], goal: 420), (0, 480));
    expect(sleep.scale(values: [300], goal: 540), (0, 600));
    expect(sleep.scale(values: []), (0, 120));
  });
}
