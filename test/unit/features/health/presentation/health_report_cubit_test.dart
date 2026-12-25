import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/core/error/failure.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/watch_option.dart';
import 'package:ultima_companion/features/health/domain/entities/health_day.dart';
import 'package:ultima_companion/features/health/domain/enums/health_section.dart';
import 'package:ultima_companion/features/health/presentation/bloc/health_report_cubit.dart';
import 'package:ultima_companion/features/health/presentation/enums/health_metric.dart';
import 'package:ultima_companion/features/health/presentation/enums/health_notice.dart';
import 'package:ultima_companion/features/health/presentation/enums/report_sort.dart';

import '../../../../helpers/health_manage_mocks.dart';
import '../../../../widget/helpers/dashboard_harness.dart';

void main() {
  setUpAll(() {
    registerFallbackValue(HealthSection.steps);
    registerFallbackValue(DateTime(2026));
    registerFallbackValue(HealthDay(date: DateTime(2026)));
  });

  final today = HealthReportState.midnight(DateTime.now());
  final read = HealthDay(date: today, steps: 8420);

  final edit = MockEditHealthSection();
  final deleteSection = MockDeleteHealthSection();
  final deleteDay = MockDeleteHealthDay();

  HealthReportCubit build(
    DashboardHarness harness, {
    HealthMetric metric = HealthMetric.steps,
  }) => HealthReportCubit(
    metric: metric,
    getHistory: harness.history,
    syncHistory: harness.sync,
    editSection: edit,
    deleteSection: deleteSection,
    deleteDay: deleteDay,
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

  group('editing and deleting', () {
    final edited = HealthDay(date: today, steps: 9000, distanceMeters: 7000);

    blocTest<HealthReportCubit, HealthReportState>(
      'an edit becomes the new day list and is announced once',
      setUp: () => when(
        () => edit(
          day: any(named: 'day'),
          section: HealthSection.steps,
        ),
      ).thenAnswer((_) async => Right([edited])),
      build: () => build(DashboardHarness(saved: [read])),
      act: (cubit) =>
          cubit.edit(date: today, values: {'steps': 9000, 'distance': 7000}),
      expect: () => [
        HealthReportState(
          metric: HealthMetric.steps,
          today: today,
          days: [edited],
          notice: HealthNotice.edited,
        ),
        HealthReportState(
          metric: HealthMetric.steps,
          today: today,
          days: [edited],
        ),
      ],
      verify: (_) => verify(
        () => edit(day: edited, section: HealthSection.steps),
      ).called(1),
    );

    blocTest<HealthReportCubit, HealthReportState>(
      'a failed edit keeps the days and says so',
      setUp: () => when(
        () => edit(
          day: any(named: 'day'),
          section: any(named: 'section'),
        ),
      ).thenAnswer((_) async => const Left(Failure.unknown())),
      build: () => build(DashboardHarness(saved: [read])),
      act: (cubit) =>
          cubit.edit(date: today, values: {'steps': 1, 'distance': null}),
      expect: () => [
        HealthReportState(
          metric: HealthMetric.steps,
          today: today,
          days: [read],
          notice: HealthNotice.failed,
        ),
        HealthReportState(
          metric: HealthMetric.steps,
          today: today,
          days: [read],
        ),
      ],
    );

    blocTest<HealthReportCubit, HealthReportState>(
      'deleting a metric clears only this report section',
      setUp: () => when(
        () => deleteSection(date: today, section: HealthSection.sleep),
      ).thenAnswer((_) async => Right([read])),
      build: () =>
          build(DashboardHarness(saved: [read]), metric: HealthMetric.sleep),
      act: (cubit) => cubit.deleteMetric(date: today),
      verify: (cubit) {
        verify(
          () => deleteSection(date: today, section: HealthSection.sleep),
        ).called(1);
        expect(cubit.state.days, [read]);
      },
      expect: () => [
        isA<HealthReportState>().having(
          (state) => state.notice,
          'notice',
          HealthNotice.metricDeleted,
        ),
        isA<HealthReportState>().having(
          (state) => state.notice,
          'notice',
          isNull,
        ),
      ],
    );

    blocTest<HealthReportCubit, HealthReportState>(
      'deleting a day drops it from the report',
      setUp: () => when(
        () => deleteDay(date: today),
      ).thenAnswer((_) async => const Right([])),
      build: () => build(DashboardHarness(saved: [read])),
      act: (cubit) => cubit.deleteDay(date: today),
      verify: (cubit) => expect(cubit.state.days, isEmpty),
      expect: () => [
        isA<HealthReportState>().having(
          (state) => state.notice,
          'notice',
          HealthNotice.dayDeleted,
        ),
        isA<HealthReportState>().having(
          (state) => state.notice,
          'notice',
          isNull,
        ),
      ],
    );
  });
}
