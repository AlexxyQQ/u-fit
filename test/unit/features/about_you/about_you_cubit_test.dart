import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/core/presentation/design/enums/status_tone.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/watch_option.dart';
import 'package:ultima_companion/features/about_you/presentation/bloc/about_you_cubit.dart';
import 'package:ultima_companion/features/about_you/presentation/enums/about_metric.dart';
import 'package:ultima_companion/features/about_you/presentation/models/about_row.dart';
import 'package:ultima_companion/features/health/domain/entities/health_day.dart';

import '../../../helpers/about_you_harness.dart';

void main() {
  final today = DateTime(2026, 12, 14, 15);

  AboutYouState state({
    List<int> profile = const [175, 70, 25, 0],
    List<HealthDay> days = const [],
    int? goal,
  }) =>
      AboutYouState(today: today, profile: profile, days: days, stepGoal: goal);

  test('works out energy, heart rate and step length', () {
    final man = state(goal: 10000);
    expect(man.restingKcal, 1674);
    expect(man.restingKcalShown, 1670);
    expect(man.dailyKcal, isNull);
    expect(man.maxHeartRate, 195);
    expect(man.stepLengthCm, closeTo(72.6, 0.1));
    expect(man.goalKm, closeTo(7.26, 0.01));
    expect(state(profile: [175, 70, 25, 1]).restingKcal, 1508);
    expect(state(profile: [175, 70, 25, 1]).stepLengthCm, closeTo(72.3, 0.1));
  });

  test('the daily figure follows the average steps', () {
    for (final (steps, kcal) in [
      (4999, 2010),
      (5000, 2300),
      (7500, 2590),
      (10000, 2890),
    ]) {
      final read = state(
        days: [HealthDay(date: DateTime(2026, 12, 14), steps: steps)],
      );
      expect(read.dailyKcal, kcal, reason: '$steps steps');
    }
  });

  test('averages only the last seven days that have readings', () {
    final read = state(
      goal: 8000,
      days: [
        HealthDay(date: DateTime(2026, 12, 14), steps: 6000),
        HealthDay(date: DateTime(2026, 12, 8), steps: 4000),
        HealthDay(date: DateTime(2026, 12, 7), steps: 90000),
      ],
    );
    expect(read.rows.single.average, 5000);
    expect(state(goal: 8000).rows, isEmpty);
  });

  test('under 18 has no resting heart rate row', () {
    final days = [HealthDay(date: DateTime(2026, 12, 14), heartLow: 70)];
    expect(state(days: days).rows.single.metric, AboutMetric.heart);
    expect(state(profile: [160, 50, 12, 0], days: days).rows, isEmpty);
  });

  test('status follows the limits', () {
    StatusTone tone(AboutMetric metric, int average, int low, [int? high]) =>
        AboutRow(metric: metric, average: average, low: low, high: high).tone;
    expect(tone(AboutMetric.steps, 7999, 8000), StatusTone.warning);
    expect(tone(AboutMetric.steps, 8000, 8000), StatusTone.success);
    expect(tone(AboutMetric.sleep, 419, 420), StatusTone.warning);
    expect(tone(AboutMetric.heart, 59, 60, 100), StatusTone.info);
    expect(tone(AboutMetric.heart, 100, 60, 100), StatusTone.success);
    expect(tone(AboutMetric.heart, 101, 60, 100), StatusTone.error);
  });

  test('saves once after a scrub and keeps a pending save on close', () async {
    final harness = AboutYouHarness();
    final cubit = harness.cubit();
    await cubit.load(sync: false);
    cubit
      ..changeProfile(age: 30)
      ..changeProfile(age: 31);
    verifyNever(
      () => harness.write(
        option: any(named: 'option'),
        values: any(named: 'values'),
      ),
    );

    await cubit.close();

    verify(
      () =>
          harness.write(option: WatchOption.profile, values: [175, 70, 31, 0]),
    ).called(1);
    verifyNever(() => harness.sync());
  });

  test('shows days edited or deleted on a report page', () async {
    final harness = AboutYouHarness();
    final changes = StreamController<List<HealthDay>>.broadcast();
    when(() => harness.observe()).thenAnswer((_) => changes.stream);
    final cubit = harness.cubit();
    final edited = HealthDay(date: DateTime(2026, 12, 14), steps: 9000);

    changes.add([edited]);
    await Future<void>.delayed(Duration.zero);

    expect(cubit.state.days, [edited]);
    await cubit.close();
    await changes.close();
  });
}
