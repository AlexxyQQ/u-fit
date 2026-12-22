import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/core/error/failure.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/watch_option.dart';
import 'package:ultima_companion/features/health/domain/entities/health_day.dart';
import 'package:ultima_companion/features/health/presentation/bloc/health_report_cubit.dart';
import 'package:ultima_companion/features/health/presentation/enums/health_metric.dart';
import 'package:ultima_companion/features/health/presentation/enums/report_sort.dart';

import '../../../../widget/helpers/dashboard_harness.dart';

void main() {
  final today = HealthReportState.midnight(DateTime.now());
  final read = HealthDay(date: today, steps: 8420);

  HealthReportCubit build(DashboardHarness harness) => HealthReportCubit(
    metric: HealthMetric.steps,
    getHistory: harness.history,
    syncHistory: harness.sync,
    readStepGoal: harness.goal,
    readOption: harness.option,
  );

  test('starts from the saved history', () {
    final cubit = build(DashboardHarness(saved: [read]));
    expect(cubit.state.days, [read]);
    expect(cubit.state.stepGoal, isNull);
  });

  blocTest<HealthReportCubit, HealthReportState>(
    'sync keeps the saved days and reads no goal when the watch is silent',
    build: () => build(DashboardHarness(saved: [read])),
    act: (cubit) => cubit.sync(),
    verify: (cubit) {
      expect(cubit.state.days, [read]);
      expect(cubit.state.stepGoal, isNull);
      expect(cubit.state.syncing, isFalse);
    },
  );

  blocTest<HealthReportCubit, HealthReportState>(
    'sync reads the days, step goal, calorie goal and age',
    build: () {
      final harness = DashboardHarness();
      when(() => harness.sync()).thenAnswer((_) async => Right([read]));
      when(() => harness.goal()).thenAnswer((_) async => const Right(8000));
      when(
        () => harness.option(option: WatchOption.dailyGoals),
      ).thenAnswer((_) async => const Right([8000, 500, 30]));
      when(
        () => harness.option(option: WatchOption.profile),
      ).thenAnswer((_) async => const Right([170, 65, 31, 0]));
      return build(harness);
    },
    act: (cubit) => cubit.sync(),
    verify: (cubit) {
      expect(cubit.state.days, [read]);
      expect(cubit.state.stepGoal, 8000);
      expect(cubit.state.calorieGoal, 500);
      expect(cubit.state.age, 31);
    },
  );

  blocTest<HealthReportCubit, HealthReportState>(
    'a goal that reads zero is no goal',
    build: () {
      final harness = DashboardHarness();
      when(() => harness.goal()).thenAnswer((_) async => const Right(0));
      when(
        () => harness.sync(),
      ).thenAnswer((_) async => const Left(Failure.unknown()));
      return build(harness);
    },
    act: (cubit) => cubit.sync(),
    verify: (cubit) => expect(cubit.state.stepGoal, isNull),
  );

  blocTest<HealthReportCubit, HealthReportState>(
    'sort changes the record order only',
    build: () => build(DashboardHarness(saved: [read])),
    act: (cubit) => cubit.sort(sort: ReportSort.lowest),
    verify: (cubit) {
      expect(cubit.state.sort, ReportSort.lowest);
      expect(cubit.state.days, [read]);
    },
  );
}
