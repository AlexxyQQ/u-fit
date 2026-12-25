import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/core/error/failure.dart';
import 'package:ultima_companion/core/presentation/design/enums/heart_zone.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/watch_option.dart';
import 'package:ultima_companion/features/exercise/domain/entities/workout.dart';
import 'package:ultima_companion/features/exercise/domain/enums/distance_unit.dart';
import 'package:ultima_companion/features/exercise/domain/enums/pool_length.dart';
import 'package:ultima_companion/features/exercise/domain/enums/sport_kind.dart';
import 'package:ultima_companion/features/exercise/domain/usecases/get_workout_use_case.dart';
import 'package:ultima_companion/features/exercise/domain/usecases/save_workout_use_case.dart';
import 'package:ultima_companion/features/exercise/domain/usecases/share_workout_to_strava_use_case.dart';
import 'package:ultima_companion/features/exercise/presentation/bloc/workout_cubit.dart';
import 'package:ultima_companion/features/exercise/presentation/enums/exercise_status.dart';
import 'package:ultima_companion/features/exercise/presentation/enums/workout_notice.dart';
import 'package:ultima_companion/features/watch_settings/domain/usecases/read_watch_option_use_case.dart';
import 'package:ultima_companion/features/watch_settings/domain/usecases/read_watch_units_use_case.dart';

import '../../../../../helpers/workout_manage_mocks.dart';
import '../../../../../widget/helpers/test_app.dart';

class _Get extends Mock implements GetWorkoutUseCase {}

class _Save extends Mock implements SaveWorkoutUseCase {}

class _Share extends Mock implements ShareWorkoutToStravaUseCase {}

class _Option extends Mock implements ReadWatchOptionUseCase {}

class _Units extends Mock implements ReadWatchUnitsUseCase {}

void main() {
  late _Get get;
  late _Save save;
  late _Share share;
  late _Option option;
  late _Units units;
  late MockUpdateWorkout update;
  late MockDeleteWorkout delete;

  final run = Workout(
    id: '1',
    sport: SportKind.run,
    startedAt: DateTime(2026, 12, 22, 8),
    seconds: 1500,
    meters: 5200,
    steps: 6000,
    calories: 300,
    saved: false,
    heartAverage: 150,
    heartHigh: 175,
    kilometreSplits: const [330, 300, 310, 320, 340],
    mileSplits: const [500, 480],
  );

  WorkoutCubit build() => WorkoutCubit(
    id: '1',
    getWorkout: get,
    saveWorkout: save,
    shareWorkout: share,
    updateWorkout: update,
    deleteWorkout: delete,
    readOption: option,
    readUnits: units,
  );

  setUpAll(() {
    loadTestTranslations();
    registerFallbackValue(
      Workout(
        id: 'x',
        sport: SportKind.run,
        startedAt: DateTime(2026),
        seconds: 1,
        meters: 0,
        steps: 0,
        calories: 0,
        saved: true,
      ),
    );
  });

  setUp(() {
    get = _Get();
    save = _Save();
    share = _Share();
    option = _Option();
    units = _Units();
    update = MockUpdateWorkout();
    delete = MockDeleteWorkout();
    when(() => get(id: '1')).thenAnswer((_) async => Right(run));
    when(
      () => option(option: WatchOption.profile),
    ).thenAnswer((_) async => const Right([175, 70, 30, 0]));
    when(() => units()).thenAnswer((_) async => const Right(0));
  });

  blocTest<WorkoutCubit, WorkoutState>(
    'loads the workout with the age and unit from the watch',
    build: build,
    act: (cubit) => cubit.load(),
    expect: () => [
      const WorkoutState(),
      WorkoutState(status: ExerciseStatus.ready, workout: run, age: 30),
    ],
  );

  blocTest<WorkoutCubit, WorkoutState>(
    'reads the distance unit from the watch',
    setUp: () => when(() => units()).thenAnswer((_) async => const Right(1)),
    build: build,
    act: (cubit) => cubit.load(),
    verify: (cubit) => expect(cubit.state.unit, DistanceUnit.miles),
  );

  blocTest<WorkoutCubit, WorkoutState>(
    'a workout that is not found keeps the failure and the notice',
    setUp: () => when(() => get(id: '1')).thenAnswer(
      (_) async =>
          const Left(Failure(messageKey: 'features.exercise.toast.notFound')),
    ),
    build: build,
    act: (cubit) => cubit.load(),
    expect: () => [
      const WorkoutState(),
      const WorkoutState(
        status: ExerciseStatus.failure,
        failure: Failure(messageKey: 'features.exercise.toast.notFound'),
        notice: WorkoutNotice.notFound,
      ),
    ],
  );

  blocTest<WorkoutCubit, WorkoutState>(
    'saving marks the workout saved and announces it once',
    setUp: () => when(
      () => save(id: '1'),
    ).thenAnswer((_) async => Right(run.copyWith(saved: true))),
    build: build,
    seed: () => WorkoutState(status: ExerciseStatus.ready, workout: run),
    act: (cubit) => cubit.save(),
    expect: () => [
      WorkoutState(status: ExerciseStatus.ready, workout: run, saving: true),
      WorkoutState(
        status: ExerciseStatus.ready,
        workout: run.copyWith(saved: true),
        notice: WorkoutNotice.saved,
      ),
      WorkoutState(
        status: ExerciseStatus.ready,
        workout: run.copyWith(saved: true),
      ),
    ],
    verify: (_) => verify(() => save(id: '1')).called(1),
  );

  blocTest<WorkoutCubit, WorkoutState>(
    'a failed save reports it and keeps the workout unsaved',
    setUp: () => when(
      () => save(id: '1'),
    ).thenAnswer((_) async => const Left(Failure.unknown())),
    build: build,
    seed: () => WorkoutState(status: ExerciseStatus.ready, workout: run),
    act: (cubit) => cubit.save(),
    expect: () => [
      WorkoutState(status: ExerciseStatus.ready, workout: run, saving: true),
      WorkoutState(
        status: ExerciseStatus.ready,
        workout: run,
        notice: WorkoutNotice.saveFailed,
      ),
      WorkoutState(status: ExerciseStatus.ready, workout: run),
    ],
  );

  blocTest<WorkoutCubit, WorkoutState>(
    'a saved workout is not saved again',
    build: build,
    seed: () => WorkoutState(
      status: ExerciseStatus.ready,
      workout: run.copyWith(saved: true),
    ),
    act: (cubit) => cubit.save(),
    expect: () => <WorkoutState>[],
    verify: (_) => verifyNever(() => save(id: any(named: 'id'))),
  );

  blocTest<WorkoutCubit, WorkoutState>(
    'sharing to Strava calls the use case and says it arrives later',
    setUp: () => when(
      () => share(id: '1'),
    ).thenAnswer((_) async => Right(run.copyWith(saved: true))),
    build: build,
    seed: () => WorkoutState(status: ExerciseStatus.ready, workout: run),
    act: (cubit) => cubit.shareToStrava(),
    expect: () => [
      WorkoutState(status: ExerciseStatus.ready, workout: run, saving: true),
      WorkoutState(
        status: ExerciseStatus.ready,
        workout: run.copyWith(saved: true),
        notice: WorkoutNotice.stravaLater,
      ),
      WorkoutState(
        status: ExerciseStatus.ready,
        workout: run.copyWith(saved: true),
      ),
    ],
    verify: (_) => verify(() => share(id: '1')).called(1),
  );

  test('finds the fastest and slowest split', () {
    final state = WorkoutState(status: ExerciseStatus.ready, workout: run);

    expect(state.splits, [330, 300, 310, 320, 340]);
    expect(state.fastestIndex, 1);
    expect(state.fastest, 300);
    expect(state.slowest, 340);
  });

  test('uses mile splits when the watch is set to miles', () {
    final state = WorkoutState(
      status: ExerciseStatus.ready,
      workout: run,
      unit: DistanceUnit.miles,
    );

    expect(state.splits, [500, 480]);
    expect(state.fastestIndex, 1);
    expect(state.unitName, 'mile');
  });

  test('swimming and free training have no splits', () {
    final swim = WorkoutState(
      status: ExerciseStatus.ready,
      workout: run.copyWith(sport: SportKind.swim),
    );

    expect(swim.splits, isEmpty);
    expect(swim.fastestIndex, -1);
    expect(swim.slowest, 0);
  });

  test('puts the average heart rate in a zone for the age', () {
    final state = WorkoutState(
      status: ExerciseStatus.ready,
      workout: run,
      age: 30,
    );

    expect(state.zone, HeartZone.aerobic);
    expect(state.zoneAt(bpm: 175), closeTo(0.842, 0.001));
    expect(
      WorkoutState(
        status: ExerciseStatus.ready,
        workout: run.copyWith(heartAverage: null, heartHigh: null),
      ).zone,
      isNull,
    );
  });

  test('describes the splits and the heart rate for assistive tech', () {
    final state = WorkoutState(
      status: ExerciseStatus.ready,
      workout: run,
      age: 30,
    );

    expect(
      state.splitsLabel,
      'Splits per km: 5:30, 5:00, 5:10, 5:20, 5:40. Fastest is km 2, 5:00.',
    );
    expect(
      state.heartLabel,
      'Average heart rate 150 bpm, highest 175 bpm. Average is zone 3, Aerobic.',
    );
  });

  test('a run lists time, pace, steps and calories', () {
    final stats = WorkoutState(
      status: ExerciseStatus.ready,
      workout: run,
    ).stats;

    expect(stats.map((stat) => stat.identifier), [
      'workout_time',
      'workout_pace',
      'workout_steps',
      'workout_calories',
    ]);
    expect(stats.map((stat) => stat.value), [
      '25:00',
      '4:48 /km',
      '6,000',
      '300 kcal',
    ]);
  });

  test('swimming lists time, distance, per 100 m and calories', () {
    final stats = WorkoutState(
      status: ExerciseStatus.ready,
      workout: run.copyWith(
        sport: SportKind.swim,
        steps: 0,
        meters: 500,
        laps: 20,
        pool: PoolLength.short,
      ),
    ).stats;

    expect(stats.map((stat) => stat.identifier), [
      'workout_time',
      'workout_distance',
      'workout_pace',
      'workout_calories',
    ]);
    expect(stats[2].value, '5:00');
  });

  test('free training has no time tile and hides steps at zero', () {
    final stats = WorkoutState(
      status: ExerciseStatus.ready,
      workout: run.copyWith(sport: SportKind.free, steps: 0),
    ).stats;

    expect(stats.map((stat) => stat.identifier), ['workout_calories']);
  });

  final stored = run.copyWith(saved: true);
  final changed = stored.copyWith(seconds: 900);

  blocTest<WorkoutCubit, WorkoutState>(
    'editing a saved workout shows the new values and announces it once',
    setUp: () => when(
      () => update(workout: changed),
    ).thenAnswer((_) async => Right(changed)),
    build: build,
    seed: () => WorkoutState(status: ExerciseStatus.ready, workout: stored),
    act: (cubit) => cubit.edit(workout: changed),
    expect: () => [
      WorkoutState(status: ExerciseStatus.ready, workout: stored, saving: true),
      WorkoutState(
        status: ExerciseStatus.ready,
        workout: changed,
        notice: WorkoutNotice.edited,
      ),
      WorkoutState(status: ExerciseStatus.ready, workout: changed),
    ],
  );

  blocTest<WorkoutCubit, WorkoutState>(
    'a failed edit keeps the old workout and says so',
    setUp: () => when(
      () => update(workout: changed),
    ).thenAnswer((_) async => const Left(Failure.unknown())),
    build: build,
    seed: () => WorkoutState(status: ExerciseStatus.ready, workout: stored),
    act: (cubit) => cubit.edit(workout: changed),
    expect: () => [
      WorkoutState(status: ExerciseStatus.ready, workout: stored, saving: true),
      WorkoutState(
        status: ExerciseStatus.ready,
        workout: stored,
        notice: WorkoutNotice.editFailed,
      ),
      WorkoutState(status: ExerciseStatus.ready, workout: stored),
    ],
  );

  blocTest<WorkoutCubit, WorkoutState>(
    'a workout that is not saved cannot be edited or deleted',
    build: build,
    seed: () => WorkoutState(status: ExerciseStatus.ready, workout: run),
    act: (cubit) async {
      await cubit.edit(workout: changed);
      await cubit.delete();
    },
    expect: () => const <WorkoutState>[],
    verify: (_) {
      verifyNever(() => update(workout: any(named: 'workout')));
      verifyNever(() => delete(id: any(named: 'id')));
    },
  );

  blocTest<WorkoutCubit, WorkoutState>(
    'deleting announces the deletion once',
    setUp: () =>
        when(() => delete(id: '1')).thenAnswer((_) async => const Right(null)),
    build: build,
    seed: () => WorkoutState(status: ExerciseStatus.ready, workout: stored),
    act: (cubit) => cubit.delete(),
    expect: () => [
      WorkoutState(status: ExerciseStatus.ready, workout: stored, saving: true),
      WorkoutState(
        status: ExerciseStatus.ready,
        workout: stored,
        notice: WorkoutNotice.deleted,
      ),
      WorkoutState(status: ExerciseStatus.ready, workout: stored),
    ],
  );

  blocTest<WorkoutCubit, WorkoutState>(
    'a failed delete keeps the workout and says so',
    setUp: () => when(
      () => delete(id: '1'),
    ).thenAnswer((_) async => const Left(Failure.unknown())),
    build: build,
    seed: () => WorkoutState(status: ExerciseStatus.ready, workout: stored),
    act: (cubit) => cubit.delete(),
    expect: () => [
      WorkoutState(status: ExerciseStatus.ready, workout: stored, saving: true),
      WorkoutState(
        status: ExerciseStatus.ready,
        workout: stored,
        notice: WorkoutNotice.deleteFailed,
      ),
      WorkoutState(status: ExerciseStatus.ready, workout: stored),
    ],
  );
}
