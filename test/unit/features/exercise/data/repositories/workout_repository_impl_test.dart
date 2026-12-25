import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/config/constants/gen/locale_keys.g.dart';
import 'package:ultima_companion/core/error/app_exception.dart';
import 'package:ultima_companion/core/error/failure.dart';
import 'package:ultima_companion/core/error/typedef.dart';
import 'package:ultima_companion/features/exercise/data/data_sources/local/workout_location_data_source.dart';
import 'package:ultima_companion/features/exercise/data/data_sources/local/workout_sensor_data_source.dart';
import 'package:ultima_companion/features/exercise/data/repositories/workout_repository_impl.dart';
import 'package:ultima_companion/features/exercise/domain/entities/route_point.dart';
import 'package:ultima_companion/features/exercise/domain/entities/workout.dart';
import 'package:ultima_companion/features/exercise/domain/enums/distance_unit.dart';
import 'package:ultima_companion/features/exercise/domain/enums/pool_length.dart';
import 'package:ultima_companion/features/exercise/domain/enums/sport_kind.dart';
import 'package:ultima_companion/features/exercise/domain/params/start_workout_params.dart';

import '../../../../../helpers/in_memory_preferences_store.dart';

class _MockLocation extends Mock implements WorkoutLocationDataSource {}

class _MockSensors extends Mock implements WorkoutSensorDataSource {}

void main() {
  late InMemoryPreferencesStore preferences;
  late _MockLocation location;
  late _MockSensors sensors;
  late StreamController<RoutePoint> points;
  late StreamController<int> heart;
  late StreamController<int> steps;
  late DateTime clock;

  setUp(() {
    preferences = InMemoryPreferencesStore();
    location = _MockLocation();
    sensors = _MockSensors();
    points = StreamController<RoutePoint>.broadcast();
    heart = StreamController<int>.broadcast();
    steps = StreamController<int>.broadcast();
    clock = DateTime(2026, 5, 1, 8);
    when(() => location.track()).thenAnswer((_) => points.stream);
    when(() => sensors.heartRates()).thenAnswer((_) => heart.stream);
    when(() => sensors.stepTotals()).thenAnswer((_) => steps.stream);
  });

  tearDown(() async {
    await points.close();
    await heart.close();
    await steps.close();
  });

  WorkoutRepositoryImpl build() => WorkoutRepositoryImpl(
    preferences: preferences,
    location: location,
    sensors: sensors,
    now: () => clock,
  );

  RoutePoint at(double latitude, [double longitude = 85]) => RoutePoint(
    latitude: latitude,
    longitude: longitude,
    time: DateTime.utc(2026),
  );

  T right<T>(FakeAsync async, ResultFuture<T> result) {
    late T value;
    unawaited(
      result.then(
        (either) => either.fold(
          (failure) => fail('Expected a result, got $failure'),
          (ok) => value = ok,
        ),
      ),
    );
    async
      ..flushMicrotasks()
      ..elapse(Duration.zero);
    return value;
  }

  Failure left<T>(FakeAsync async, ResultFuture<T> result) {
    late Failure value;
    unawaited(
      result.then(
        (either) => either.fold(
          (failure) => value = failure,
          (ok) => fail('Expected a failure, got $ok'),
        ),
      ),
    );
    async
      ..flushMicrotasks()
      ..elapse(Duration.zero);
    return value;
  }

  const run = StartWorkoutParams(sport: SportKind.run, weightKg: 70);
  const swim = StartWorkoutParams(sport: SportKind.swim, weightKg: 70);
  const free = StartWorkoutParams(sport: SportKind.free, weightKg: 70);

  test('timer keeps its seconds while paused', () {
    fakeAsync((async) {
      final repository = build();
      right(async, repository.startWorkout(params: free));
      async.elapse(const Duration(seconds: 3));
      right(async, repository.togglePause());
      async.elapse(const Duration(seconds: 5));

      expect(repository.currentLive!.seconds, 3);
      expect(repository.currentLive!.isPaused, isTrue);

      right(async, repository.togglePause());
      async.elapse(const Duration(seconds: 2));

      expect(repository.currentLive!.seconds, 5);
    });
  });

  test('finishing below one second fails with the tooShort key', () {
    fakeAsync((async) {
      final repository = build();
      right(async, repository.startWorkout(params: free));

      final failure = left(async, repository.finishWorkout());

      expect(failure.messageKey, LocaleKeys.features_exercise_toast_tooShort);
      expect(repository.currentLive, isNotNull);
    });
  });

  test('calories follow met × weight × hours', () {
    fakeAsync((async) {
      final repository = build();
      right(async, repository.startWorkout(params: run));
      async.elapse(const Duration(seconds: 1800));

      expect(repository.currentLive!.calories, (9.8 * 70 * 0.5).round());
    });
  });

  test('route distance sums haversine legs', () {
    fakeAsync((async) {
      final repository = build();
      right(async, repository.startWorkout(params: run));
      points
        ..add(at(0))
        ..add(at(0.01))
        ..add(at(0.02));
      async.flushMicrotasks();

      expect(repository.currentLive!.meters, closeTo(2223.9, 1));
      expect(repository.currentLive!.route, hasLength(3));
      expect(repository.currentLive!.locating, isFalse);
    });
  });

  test('points that arrive while paused add no distance', () {
    fakeAsync((async) {
      final repository = build();
      right(async, repository.startWorkout(params: run));
      points.add(at(0));
      async.flushMicrotasks();
      right(async, repository.togglePause());
      points
        ..add(at(1))
        ..add(at(1.001));
      async.flushMicrotasks();
      right(async, repository.togglePause());
      points.add(at(1.002));
      async.flushMicrotasks();

      expect(repository.currentLive!.meters, 0);
      expect(repository.currentLive!.route, hasLength(4));
    });
  });

  test('swim distance is laps × pool length', () {
    fakeAsync((async) {
      final repository = build();
      right(async, repository.startWorkout(params: swim));
      right(async, repository.changeLaps(delta: 3));
      right(async, repository.setPoolLength(pool: PoolLength.long));

      expect(repository.currentLive!.meters, 150);

      right(async, repository.changeLaps(delta: -10));

      expect(repository.currentLive!.laps, 0);
      expect(repository.currentLive!.meters, 0);
      verifyNever(() => location.track());
      verifyNever(() => sensors.heartRates());
    });
  });

  test('steps count from the first total after the start', () {
    fakeAsync((async) {
      final repository = build();
      right(async, repository.startWorkout(params: run));
      steps
        ..add(1000)
        ..add(1040)
        ..add(1100);
      async.flushMicrotasks();

      expect(repository.currentLive!.steps, 100);
    });
  });

  test('heart rate keeps the latest and finishes with average and high', () {
    fakeAsync((async) {
      final repository = build();
      right(async, repository.startWorkout(params: run));
      heart
        ..add(100)
        ..add(140)
        ..add(120);
      async
        ..flushMicrotasks()
        ..elapse(const Duration(seconds: 2));

      expect(repository.currentLive!.heartRate, 120);

      final workout = right<Workout>(async, repository.finishWorkout());

      expect(workout.heartAverage, 120);
      expect(workout.heartHigh, 140);
      expect(workout.hasHeart, isTrue);
    });
  });

  test('a workout without heart samples has no heart summary', () {
    fakeAsync((async) {
      final repository = build();
      right(async, repository.startWorkout(params: run));
      async.elapse(const Duration(seconds: 2));

      final workout = right<Workout>(async, repository.finishWorkout());

      expect(workout.hasHeart, isFalse);
    });
  });

  test('splits are computed per kilometre and per mile', () {
    fakeAsync((async) {
      final repository = build();
      right(async, repository.startWorkout(params: run));
      points.add(at(0));
      async.flushMicrotasks();
      for (var step = 1; step <= 4; step++) {
        async.elapse(const Duration(seconds: 300));
        points.add(at(step * 0.0135));
        async.flushMicrotasks();
      }

      final workout = right<Workout>(async, repository.finishWorkout());

      expect(workout.splitsIn(unit: DistanceUnit.kilometres), hasLength(6));
      expect(workout.splitsIn(unit: DistanceUnit.miles), hasLength(3));
      expect(
        workout.splitsIn(unit: DistanceUnit.kilometres).first,
        inInclusiveRange(190, 210),
      );
      expect(
        workout.splitsIn(unit: DistanceUnit.miles).first,
        inInclusiveRange(320, 340),
      );
    });
  });

  test('finish keeps at most 500 route points', () {
    fakeAsync((async) {
      final repository = build();
      right(async, repository.startWorkout(params: run));
      for (var i = 0; i < 1200; i++) {
        points.add(at(i * 0.0001));
      }
      async
        ..flushMicrotasks()
        ..elapse(const Duration(seconds: 1));

      final workout = right<Workout>(async, repository.finishWorkout());

      expect(workout.route, hasLength(500));
      expect(workout.route.first.latitude, 0);
      expect(workout.route.last.latitude, closeTo(0.1199, 1e-9));
    });
  });

  test('finish stops the session and the pending workout is not saved', () {
    fakeAsync((async) {
      final repository = build();
      final lives = <Object?>[];
      repository.live.listen(lives.add);
      right(async, repository.startWorkout(params: free));
      async.elapse(const Duration(seconds: 2));

      final workout = right<Workout>(async, repository.finishWorkout());
      async.elapse(const Duration(seconds: 5));

      expect(workout.saved, isFalse);
      expect(workout.id, clock.microsecondsSinceEpoch.toString());
      expect(repository.currentLive, isNull);
      expect(lives.last, isNull);
      expect(right<List<Workout>>(async, repository.getWorkouts()), isEmpty);
      expect(
        right<Workout>(async, repository.getWorkout(id: workout.id)),
        workout,
      );
    });
  });

  test('save persists the workout and emits the changed list', () {
    fakeAsync((async) {
      final repository = build();
      final emitted = <List<Workout>>[];
      repository.changes.listen(emitted.add);
      right(async, repository.startWorkout(params: free));
      async.elapse(const Duration(seconds: 2));
      final pending = right<Workout>(async, repository.finishWorkout());

      final saved = right<Workout>(
        async,
        repository.saveWorkout(id: pending.id),
      );

      expect(saved.saved, isTrue);
      expect(emitted.single.single.id, pending.id);
      expect(preferences.getString(key: 'exercise.workouts'), isNotNull);
      expect(
        right<List<Workout>>(async, build().getWorkouts()).single.saved,
        isTrue,
      );
    });
  });

  test('saved workouts list newest first', () {
    fakeAsync((async) {
      final repository = build();
      for (final hour in [8, 10, 9]) {
        clock = DateTime(2026, 5, 1, hour);
        right(async, repository.startWorkout(params: free));
        async.elapse(const Duration(seconds: 1));
        final pending = right<Workout>(async, repository.finishWorkout());
        right<Workout>(async, repository.saveWorkout(id: pending.id));
      }

      final listed = right<List<Workout>>(async, repository.getWorkouts());

      expect(listed.map((w) => w.startedAt.hour), [10, 9, 8]);
    });
  });

  test('sharing to strava saves the workout without marking it shared', () {
    fakeAsync((async) {
      final repository = build();
      right(async, repository.startWorkout(params: free));
      async.elapse(const Duration(seconds: 2));
      final pending = right<Workout>(async, repository.finishWorkout());

      final shared = right<Workout>(
        async,
        repository.shareToStrava(id: pending.id),
      );

      expect(shared.saved, isTrue);
      expect(shared.sharedToStrava, isFalse);
    });
  });

  Workout saveOne(FakeAsync async, WorkoutRepositoryImpl repository) {
    right(async, repository.startWorkout(params: free));
    async.elapse(const Duration(seconds: 2));
    final pending = right<Workout>(async, repository.finishWorkout());
    return right<Workout>(async, repository.saveWorkout(id: pending.id));
  }

  test('an edited workout is stored and announced', () {
    fakeAsync((async) {
      final repository = build();
      final saved = saveOne(async, repository);
      final emitted = <List<Workout>>[];
      repository.changes.listen(emitted.add);

      final updated = right<Workout>(
        async,
        repository.updateWorkout(
          workout: saved.copyWith(seconds: 900, calories: 77),
        ),
      );

      expect(updated.seconds, 900);
      expect(emitted.single.single.calories, 77);
      final reloaded = right<Workout>(async, build().getWorkout(id: saved.id));
      expect([reloaded.seconds, reloaded.calories], [900, 77]);
    });
  });

  test('editing a workout that is not saved fails with notFound', () {
    fakeAsync((async) {
      final repository = build();
      final saved = saveOne(async, repository);

      final failure = left(
        async,
        repository.updateWorkout(workout: saved.copyWith(id: 'missing')),
      );

      expect(failure.messageKey, LocaleKeys.features_exercise_toast_notFound);
    });
  });

  test('a deleted workout is gone from storage and announced', () {
    fakeAsync((async) {
      final repository = build();
      final saved = saveOne(async, repository);
      final emitted = <List<Workout>>[];
      repository.changes.listen(emitted.add);

      right<void>(async, repository.deleteWorkout(id: saved.id));

      expect(emitted.single, isEmpty);
      expect(right<List<Workout>>(async, build().getWorkouts()), isEmpty);
    });
  });

  test('deleting an unknown workout fails with notFound', () {
    fakeAsync((async) {
      final failure = left(async, build().deleteWorkout(id: 'missing'));

      expect(failure.messageKey, LocaleKeys.features_exercise_toast_notFound);
    });
  });

  test('an unknown id fails with the notFound key', () {
    fakeAsync((async) {
      final repository = build();

      final failure = left(async, repository.getWorkout(id: 'missing'));

      expect(failure.messageKey, LocaleKeys.features_exercise_toast_notFound);
    });
  });

  test('a location failure keeps the timer running and marks locating', () {
    fakeAsync((async) {
      final repository = build();
      right(async, repository.startWorkout(params: run));
      points.addError(const PermissionException(debugMessage: 'denied'));
      async
        ..flushMicrotasks()
        ..elapse(const Duration(seconds: 4));

      expect(repository.currentLive!.locating, isTrue);
      expect(repository.currentLive!.seconds, 4);
    });
  });

  test('starting while a workout is live returns the running one', () {
    fakeAsync((async) {
      final repository = build();
      right(async, repository.startWorkout(params: free));
      async.elapse(const Duration(seconds: 2));

      final again = right(async, repository.startWorkout(params: run));

      expect(again, repository.currentLive);
      expect(repository.currentLive!.sport, SportKind.free);
    });
  });
}
