import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/config/constants/gen/locale_keys.g.dart';
import 'package:ultima_companion/core/error/failure.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/watch_option.dart';
import 'package:ultima_companion/features/exercise/domain/entities/live_workout.dart';
import 'package:ultima_companion/features/exercise/domain/entities/workout.dart';
import 'package:ultima_companion/features/exercise/domain/enums/distance_unit.dart';
import 'package:ultima_companion/features/exercise/domain/enums/sport_kind.dart';
import 'package:ultima_companion/features/exercise/domain/enums/workout_phase.dart';
import 'package:ultima_companion/features/exercise/domain/params/start_workout_params.dart';
import 'package:ultima_companion/features/exercise/domain/usecases/get_workouts_use_case.dart';
import 'package:ultima_companion/features/exercise/domain/usecases/observe_live_workout_use_case.dart';
import 'package:ultima_companion/features/exercise/domain/usecases/observe_workouts_use_case.dart';
import 'package:ultima_companion/features/exercise/domain/usecases/start_workout_use_case.dart';
import 'package:ultima_companion/features/exercise/presentation/bloc/exercise_bloc.dart';
import 'package:ultima_companion/features/exercise/presentation/enums/exercise_status.dart';
import 'package:ultima_companion/features/exercise/presentation/enums/workout_notice.dart';
import 'package:ultima_companion/features/exercise/presentation/enums/workout_sort.dart';
import 'package:ultima_companion/features/exercise/presentation/extensions/workout_text.dart';
import 'package:ultima_companion/features/watch_settings/domain/usecases/read_watch_option_use_case.dart';
import 'package:ultima_companion/features/watch_settings/domain/usecases/read_watch_units_use_case.dart';

import '../../../../../helpers/workout_manage_mocks.dart';
import '../../../../../widget/helpers/test_app.dart';

class _GetWorkouts extends Mock implements GetWorkoutsUseCase {}

class _ObserveWorkouts extends Mock implements ObserveWorkoutsUseCase {}

class _ObserveLive extends Mock implements ObserveLiveWorkoutUseCase {}

class _StartWorkout extends Mock implements StartWorkoutUseCase {}

class _ReadOption extends Mock implements ReadWatchOptionUseCase {}

class _ReadUnits extends Mock implements ReadWatchUnitsUseCase {}

void main() {
  setUpAll(() {
    loadTestTranslations();
    registerFallbackValue(
      const StartWorkoutParams(sport: SportKind.run, weightKg: 70),
    );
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

  final older = Workout(
    id: 'w1',
    sport: SportKind.walk,
    startedAt: DateTime(2026, 4, 10, 8),
    seconds: 2400,
    meters: 3200,
    steps: 4200,
    calories: 180,
    saved: true,
  );
  final newer = Workout(
    id: 'w2',
    sport: SportKind.run,
    startedAt: DateTime(2026, 4, 12, 7, 30),
    seconds: 1500,
    meters: 5000,
    steps: 4100,
    calories: 320,
    saved: true,
  );
  final liveRun = LiveWorkout(
    sport: SportKind.run,
    startedAt: DateTime(2026, 4, 12, 9),
    seconds: 95,
    phase: WorkoutPhase.running,
    meters: 420,
    steps: 500,
    calories: 25,
  );
  final pausedRun = liveRun.copyWith(phase: WorkoutPhase.paused);

  late _GetWorkouts getWorkouts;
  late _ObserveWorkouts observeWorkouts;
  late _ObserveLive observeLive;
  late _StartWorkout startWorkout;
  late _ReadOption readOption;
  late _ReadUnits readUnits;
  late MockUpdateWorkout update;
  late MockDeleteWorkout delete;
  late StreamController<List<Workout>> workoutsStream;
  late StreamController<LiveWorkout?> liveStream;

  setUp(() {
    getWorkouts = _GetWorkouts();
    observeWorkouts = _ObserveWorkouts();
    observeLive = _ObserveLive();
    startWorkout = _StartWorkout();
    readOption = _ReadOption();
    readUnits = _ReadUnits();
    update = MockUpdateWorkout();
    delete = MockDeleteWorkout();
    workoutsStream = StreamController<List<Workout>>.broadcast();
    liveStream = StreamController<LiveWorkout?>.broadcast();

    when(() => getWorkouts()).thenAnswer((_) async => Right([older, newer]));
    when(() => observeWorkouts()).thenAnswer((_) => workoutsStream.stream);
    when(() => observeLive()).thenAnswer((_) => liveStream.stream);
    when(() => observeLive.current).thenReturn(null);
    when(
      () => startWorkout(params: any(named: 'params')),
    ).thenAnswer((_) async => Right(liveRun));
    when(
      () => readOption(option: WatchOption.profile),
    ).thenAnswer((_) async => const Right([172, 78, 28, 1]));
    when(() => readUnits()).thenAnswer((_) async => const Right(0));
  });

  tearDown(() async {
    await workoutsStream.close();
    await liveStream.close();
  });

  ExerciseBloc build() => ExerciseBloc(
    getWorkouts: getWorkouts,
    observeWorkouts: observeWorkouts,
    observeLive: observeLive,
    startWorkout: startWorkout,
    updateWorkout: update,
    deleteWorkout: delete,
    readOption: readOption,
    readUnits: readUnits,
  );

  group('ExerciseBloc', () {
    blocTest<ExerciseBloc, ExerciseState>(
      'loads workouts, profile weight, and units into a ready sorted list',
      build: build,
      act: (bloc) => bloc.add(const ExerciseStarted()),
      expect: () => [
        ExerciseState(
          status: ExerciseStatus.ready,
          workouts: [older, newer],
          weightKg: 78,
        ),
      ],
      verify: (bloc) {
        expect(bloc.state.sorted, [newer, older]);
        expect(bloc.state.totalMeters, 8200);
        expect(bloc.state.totalCalories, 500);
        expect(bloc.state.totalsText, '2 workouts · 8.20 km · 500 kcal');
      },
    );

    blocTest<ExerciseBloc, ExerciseState>(
      'uses imperial units when watch reports code 1',
      setUp: () {
        when(() => readUnits()).thenAnswer((_) async => const Right(1));
      },
      build: build,
      act: (bloc) => bloc.add(const ExerciseStarted()),
      expect: () => [
        ExerciseState(
          status: ExerciseStatus.ready,
          workouts: [older, newer],
          unit: DistanceUnit.miles,
          weightKg: 78,
        ),
      ],
    );

    blocTest<ExerciseBloc, ExerciseState>(
      'sort changes the order of workouts',
      build: build,
      seed: () =>
          ExerciseState(status: ExerciseStatus.ready, workouts: [older, newer]),
      act: (bloc) => bloc
        ..add(const ExerciseSortPicked(WorkoutSort.longest))
        ..add(const ExerciseSortPicked(WorkoutSort.farthest))
        ..add(const ExerciseSortPicked(WorkoutSort.calories)),
      expect: () => [
        ExerciseState(
          status: ExerciseStatus.ready,
          sort: WorkoutSort.longest,
          workouts: [older, newer],
        ),
        ExerciseState(
          status: ExerciseStatus.ready,
          sort: WorkoutSort.farthest,
          workouts: [older, newer],
        ),
        ExerciseState(
          status: ExerciseStatus.ready,
          sort: WorkoutSort.calories,
          workouts: [older, newer],
        ),
      ],
      verify: (bloc) {
        expect(WorkoutSort.longest.apply([older, newer]), [older, newer]);
        expect(WorkoutSort.farthest.apply([older, newer]), [newer, older]);
        expect(WorkoutSort.calories.apply([older, newer]), [newer, older]);
      },
    );

    blocTest<ExerciseBloc, ExerciseState>(
      'sport pick updates selected sport, note, and start label',
      build: build,
      seed: () => const ExerciseState(status: ExerciseStatus.ready),
      act: (bloc) => bloc.add(const ExerciseSportPicked(SportKind.swim)),
      expect: () => [
        const ExerciseState(
          status: ExerciseStatus.ready,
          sport: SportKind.swim,
        ),
      ],
      verify: (bloc) {
        expect(bloc.state.startLabel, 'Start swimming');
        expect(bloc.state.noteText, contains('count laps'));
      },
    );

    blocTest<ExerciseBloc, ExerciseState>(
      'live stream updates banner getters for running and paused sessions',
      build: build,
      act: (bloc) async {
        bloc.add(const ExerciseStarted());
        await Future<void>.delayed(Duration.zero);
        liveStream.add(liveRun);
        await Future<void>.delayed(Duration.zero);
        liveStream.add(pausedRun);
      },
      expect: () => [
        ExerciseState(
          status: ExerciseStatus.ready,
          workouts: [older, newer],
          weightKg: 78,
        ),
        ExerciseState(
          status: ExerciseStatus.ready,
          workouts: [older, newer],
          live: liveRun,
          weightKg: 78,
        ),
        ExerciseState(
          status: ExerciseStatus.ready,
          workouts: [older, newer],
          live: pausedRun,
          weightKg: 78,
        ),
      ],
      verify: (bloc) {
        expect(bloc.state.showsBanner, isTrue);
        expect(bloc.state.bannerTitle, 'Paused · Running');
        expect(bloc.state.bannerTime, '1:35 elapsed · Resume when ready');
      },
    );

    blocTest<ExerciseBloc, ExerciseState>(
      'start calls use case with picked sport and default weight 70 when profile fails',
      setUp: () {
        when(
          () => readOption(option: WatchOption.profile),
        ).thenAnswer((_) async => const Left(Failure.unknown()));
      },
      build: build,
      act: (bloc) async {
        bloc.add(const ExerciseStarted());
        await Future<void>.delayed(Duration.zero);
        bloc
          ..add(const ExerciseSportPicked(SportKind.walk))
          ..add(const ExerciseStartRequested());
      },
      expect: () => [
        ExerciseState(status: ExerciseStatus.ready, workouts: [older, newer]),
        ExerciseState(
          status: ExerciseStatus.ready,
          sport: SportKind.walk,
          workouts: [older, newer],
        ),
        ExerciseState(
          status: ExerciseStatus.ready,
          sport: SportKind.walk,
          workouts: [older, newer],
          starting: true,
        ),
        ExerciseState(
          status: ExerciseStatus.ready,
          sport: SportKind.walk,
          workouts: [older, newer],
          live: liveRun,
        ),
      ],
      verify: (_) {
        verify(
          () => startWorkout(
            params: const StartWorkoutParams(
              sport: SportKind.walk,
              weightKg: 70,
            ),
          ),
        ).called(1);
      },
    );

    blocTest<ExerciseBloc, ExerciseState>(
      'start does nothing while a live workout is active',
      build: build,
      seed: () => ExerciseState(status: ExerciseStatus.ready, live: liveRun),
      act: (bloc) => bloc.add(const ExerciseStartRequested()),
      expect: () => <ExerciseState>[],
      verify: (_) {
        verifyNever(() => startWorkout(params: any(named: 'params')));
      },
    );

    blocTest<ExerciseBloc, ExerciseState>(
      'emits failure on load error and recovers on retry',
      setUp: () {
        var calls = 0;
        when(() => getWorkouts()).thenAnswer((_) async {
          calls++;
          if (calls == 1) {
            return const Left(
              Failure(
                messageKey: LocaleKeys.features_exercise_history_loadFailed,
              ),
            );
          }
          return Right([newer]);
        });
      },
      build: build,
      act: (bloc) async {
        bloc.add(const ExerciseStarted());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const ExerciseRetried());
      },
      expect: () => [
        const ExerciseState(
          status: ExerciseStatus.failure,
          weightKg: 78,
          failure: Failure(
            messageKey: LocaleKeys.features_exercise_history_loadFailed,
          ),
        ),
        const ExerciseState(weightKg: 78),
        ExerciseState(
          status: ExerciseStatus.ready,
          workouts: [newer],
          weightKg: 78,
        ),
      ],
    );
  });

  group('WorkoutText', () {
    test('formats clock, distance, pace, per100, and when', () {
      expect(WorkoutText.clock(seconds: 65), '1:05');
      expect(WorkoutText.clock(seconds: 3661), '1:01:01');
      expect(
        WorkoutText.distance(meters: 5000, unit: DistanceUnit.kilometres),
        '5.00 km',
      );
      expect(
        WorkoutText.distance(meters: 1609.344, unit: DistanceUnit.miles),
        '1.00 mi',
      );
      expect(
        WorkoutText.pace(
          seconds: 300,
          meters: 1000,
          unit: DistanceUnit.kilometres,
        ),
        '5:00 /km',
      );
      expect(
        WorkoutText.pace(seconds: 300, meters: 0, unit: DistanceUnit.miles),
        '—',
      );
      expect(WorkoutText.per100(seconds: 100, meters: 100), '1:40');
      expect(WorkoutText.per100(seconds: 100, meters: 0), '—');
      expect(WorkoutText.calories(kcal: 320), '320 kcal');
      final now = DateTime(2026, 4, 12, 18);
      expect(
        WorkoutText.when(
          at: DateTime(2026, 4, 12, 7, 5),
          now: now,
          locale: 'en_US',
        ),
        'Today, 07:05',
      );
      expect(
        WorkoutText.when(
          at: DateTime(2026, 4, 11, 19, 30),
          now: now,
          locale: 'en_US',
        ),
        'Yesterday, 19:30',
      );
      expect(
        WorkoutText.line(w: newer, unit: DistanceUnit.kilometres),
        '5.00 km · 25:00 · 320 kcal',
      );
    });
  });

  group('ExerciseBloc managing saved workouts', () {
    final changed = older.copyWith(calories: 99);

    blocTest<ExerciseBloc, ExerciseState>(
      'an edit goes to the use case and is announced once',
      setUp: () => when(
        () => update(workout: changed),
      ).thenAnswer((_) async => Right(changed)),
      build: build,
      act: (bloc) => bloc.add(ExerciseWorkoutEdited(changed)),
      expect: () => [
        const ExerciseState(notice: WorkoutNotice.edited),
        const ExerciseState(),
      ],
      verify: (_) => verify(() => update(workout: changed)).called(1),
    );

    blocTest<ExerciseBloc, ExerciseState>(
      'a failed edit says so',
      setUp: () => when(
        () => update(workout: changed),
      ).thenAnswer((_) async => const Left(Failure.unknown())),
      build: build,
      act: (bloc) => bloc.add(ExerciseWorkoutEdited(changed)),
      expect: () => [
        const ExerciseState(notice: WorkoutNotice.editFailed),
        const ExerciseState(),
      ],
    );

    blocTest<ExerciseBloc, ExerciseState>(
      'a delete goes to the use case and is announced once',
      setUp: () => when(
        () => delete(id: 'w1'),
      ).thenAnswer((_) async => const Right(null)),
      build: build,
      act: (bloc) => bloc.add(const ExerciseWorkoutDeleted('w1')),
      expect: () => [
        const ExerciseState(notice: WorkoutNotice.deleted),
        const ExerciseState(),
      ],
      verify: (_) => verify(() => delete(id: 'w1')).called(1),
    );

    blocTest<ExerciseBloc, ExerciseState>(
      'a failed delete says so',
      setUp: () => when(
        () => delete(id: 'w1'),
      ).thenAnswer((_) async => const Left(Failure.unknown())),
      build: build,
      act: (bloc) => bloc.add(const ExerciseWorkoutDeleted('w1')),
      expect: () => [
        const ExerciseState(notice: WorkoutNotice.deleteFailed),
        const ExerciseState(),
      ],
    );
  });
}
