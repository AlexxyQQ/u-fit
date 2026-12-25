import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/core/error/failure.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/watch_option.dart';
import 'package:ultima_companion/features/health/domain/entities/health_day.dart';
import 'package:ultima_companion/features/health/domain/usecases/get_health_history_use_case.dart';
import 'package:ultima_companion/features/health/domain/usecases/observe_health_history_use_case.dart';
import 'package:ultima_companion/features/health/domain/usecases/sync_health_history_use_case.dart';
import 'package:ultima_companion/features/home/presentation/bloc/watch_dashboard_cubit.dart';
import 'package:ultima_companion/features/home/presentation/enums/dashboard_notice.dart';
import 'package:ultima_companion/features/watch_faces/domain/entities/active_watch_face.dart';
import 'package:ultima_companion/features/watch_faces/domain/usecases/observe_active_watch_face_use_case.dart';
import 'package:ultima_companion/features/watch_settings/domain/usecases/check_saved_settings_use_case.dart';
import 'package:ultima_companion/features/watch_settings/domain/usecases/find_watch_use_case.dart';
import 'package:ultima_companion/features/watch_settings/domain/usecases/keep_watch_settings_use_case.dart';
import 'package:ultima_companion/features/watch_settings/domain/usecases/read_step_goal_use_case.dart';
import 'package:ultima_companion/features/watch_settings/domain/usecases/read_watch_option_use_case.dart';
import 'package:ultima_companion/features/watch_settings/domain/usecases/restore_saved_settings_use_case.dart';

class _History extends Mock implements GetHealthHistoryUseCase {}

class _Sync extends Mock implements SyncHealthHistoryUseCase {}

class _Observe extends Mock implements ObserveHealthHistoryUseCase {}

class _Goal extends Mock implements ReadStepGoalUseCase {}

class _Find extends Mock implements FindWatchUseCase {}

class _Option extends Mock implements ReadWatchOptionUseCase {}

class _Check extends Mock implements CheckSavedSettingsUseCase {}

class _Restore extends Mock implements RestoreSavedSettingsUseCase {}

class _Keep extends Mock implements KeepWatchSettingsUseCase {}

class _Face extends Mock implements ObserveActiveWatchFaceUseCase {}

void main() {
  final saved = HealthDay(date: DateTime(2026, 12, 10), steps: 4000);
  final read = HealthDay(date: DateTime(2026, 12, 11), steps: 6200);
  late _History history;
  late _Sync sync;
  late _Observe observe;
  late StreamController<List<HealthDay>> changes;
  late _Goal goal;
  late _Find find;
  late _Option option;
  late _Check check;
  late _Restore restore;
  late _Keep keep;
  late _Face face;

  setUp(() {
    face = _Face();
    history = _History();
    sync = _Sync();
    observe = _Observe();
    changes = StreamController<List<HealthDay>>.broadcast();
    when(() => observe()).thenAnswer((_) => changes.stream);
    goal = _Goal();
    find = _Find();
    option = _Option();
    check = _Check();
    restore = _Restore();
    keep = _Keep();
    when(() => history()).thenReturn([saved]);
    when(
      () => option(option: WatchOption.dailyGoals),
    ).thenAnswer((_) async => const Left(Failure.unknown()));
  });

  WatchDashboardCubit build() => WatchDashboardCubit(
    getHistory: history,
    syncHistory: sync,
    observeHistory: observe,
    readStepGoal: goal,
    readOption: option,
    findWatch: find,
    checkSettings: check,
    restoreSettings: restore,
    keepSettings: keep,
    observeFace: face,
  );

  tearDown(() => changes.close());

  test('starts with the days saved on the phone', () {
    expect(build().state.days, [saved]);
  });

  test(
    'shows days a background sync stored while the screen was open',
    () async {
      final cubit = build();
      addTearDown(cubit.close);
      changes.add([read, saved]);
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.days, [read, saved]);
      expect(cubit.state.syncedAt, isNotNull);
    },
  );

  test(
    'follows the face the watch reports and keeps it on a failed read',
    () async {
      final changes = StreamController<Either<Failure, ActiveWatchFace>>();
      addTearDown(changes.close);
      when(() => face()).thenAnswer((_) => changes.stream);
      final cubit = build()..watchFace();
      addTearDown(cubit.close);
      changes.add(const Right(ActiveWatchFace(slot: 3)));
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.face, const ActiveWatchFace(slot: 3));
      changes.add(const Left(Failure.unknown()));
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.face, const ActiveWatchFace(slot: 3));
      expect(cubit.state.faceFailed, isTrue);
      changes.add(const Right(ActiveWatchFace(slot: 7, faceId: 9)));
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.face?.slot, 7);
      expect(cubit.state.faceFailed, isFalse);
    },
  );

  blocTest<WatchDashboardCubit, WatchDashboardState>(
    'a sync stores the watch records and its goals',
    setUp: () {
      when(() => sync()).thenAnswer((_) async => Right([read, saved]));
      when(() => goal()).thenAnswer((_) async => const Right(8000));
      when(
        () => option(option: WatchOption.dailyGoals),
      ).thenAnswer((_) async => const Right([8000, 450, 30]));
    },
    build: build,
    act: (cubit) => cubit.sync(),
    verify: (cubit) {
      expect(cubit.state.days, [read, saved]);
      expect(cubit.state.stepGoal, 8000);
      expect(cubit.state.calorieGoal, 450);
      expect(cubit.state.syncing, isFalse);
      expect(cubit.state.syncedAt, isNotNull);
      expect(cubit.state.dayOf(date: DateTime(2026, 12, 11, 9)), read);
    },
  );

  blocTest<WatchDashboardCubit, WatchDashboardState>(
    'a failed sync keeps the saved days and says so',
    setUp: () => when(
      () => sync(),
    ).thenAnswer((_) async => const Left(Failure.unknown())),
    build: build,
    act: (cubit) => cubit.sync(),
    verify: (cubit) {
      expect(cubit.state.days, [saved]);
      expect(cubit.state.notice, DashboardNotice.syncFailed);
      expect(cubit.state.syncedAt, isNull);
      verifyNever(() => goal());
    },
  );

  blocTest<WatchDashboardCubit, WatchDashboardState>(
    'an automatic sync fails quietly',
    setUp: () => when(
      () => sync(),
    ).thenAnswer((_) async => const Left(Failure.unknown())),
    build: build,
    act: (cubit) => cubit.sync(quiet: true),
    verify: (cubit) => expect(cubit.state.noticeCount, 0),
  );

  blocTest<WatchDashboardCubit, WatchDashboardState>(
    'an unread goal keeps the last one',
    setUp: () {
      when(() => sync()).thenAnswer((_) async => Right([read]));
      when(() => goal()).thenAnswer((_) async => const Right(8000));
    },
    build: build,
    act: (cubit) async {
      await cubit.sync();
      when(() => goal()).thenAnswer((_) async => const Left(Failure.unknown()));
      await cubit.sync();
    },
    verify: (cubit) => expect(cubit.state.stepGoal, 8000),
  );

  blocTest<WatchDashboardCubit, WatchDashboardState>(
    'find reports whether the watch was reached',
    setUp: () => when(() => find()).thenAnswer((_) async => const Right(null)),
    build: build,
    act: (cubit) async {
      await cubit.find();
      when(() => find()).thenAnswer((_) async => const Left(Failure.unknown()));
      await cubit.find();
    },
    expect: () => [
      isA<WatchDashboardState>().having(
        (s) => s.notice,
        'notice',
        DashboardNotice.buzzing,
      ),
      isA<WatchDashboardState>().having(
        (s) => s.notice,
        'notice',
        DashboardNotice.findFailed,
      ),
    ],
  );

  blocTest<WatchDashboardCubit, WatchDashboardState>(
    'a check counts what the watch lost and keeping the watch clears it',
    setUp: () {
      when(() => check()).thenAnswer((_) async => const Right(3));
      when(() => keep()).thenAnswer((_) async => const Right(null));
    },
    build: build,
    act: (cubit) async {
      await cubit.checkSettings();
      expect(cubit.state.settingsDiffer, 3);
      await cubit.keepSettings();
    },
    verify: (cubit) => expect(cubit.state.settingsDiffer, 0),
  );

  blocTest<WatchDashboardCubit, WatchDashboardState>(
    'a restore that sends everything clears the count and says so',
    setUp: () {
      when(() => check()).thenAnswer((_) async => const Right(2));
      when(
        () => restore(),
      ).thenAnswer((_) async => const Right((sent: 2, failed: 0)));
    },
    build: build,
    act: (cubit) async {
      await cubit.checkSettings();
      await cubit.restoreSettings();
    },
    verify: (cubit) {
      expect(cubit.state.settingsDiffer, 0);
      expect(cubit.state.notice, DashboardNotice.restored);
    },
  );

  blocTest<WatchDashboardCubit, WatchDashboardState>(
    'a restore with failures keeps the card up',
    setUp: () => when(
      () => restore(),
    ).thenAnswer((_) async => const Right((sent: 1, failed: 2))),
    build: build,
    act: (cubit) => cubit.restoreSettings(),
    verify: (cubit) {
      expect(cubit.state.settingsDiffer, 2);
      expect(cubit.state.notice, DashboardNotice.restoreFailed);
    },
  );
}
