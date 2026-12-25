import 'dart:async';

import 'package:injectable/injectable.dart';
import 'package:rxdart/rxdart.dart';

import '../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../core/error/app_exception.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/guard.dart';
import '../../../../core/error/typedef.dart';
import '../../../../core/generic/data/json_collection_store.dart';
import '../../../../core/services/logger/data/app_logger.dart';
import '../../../../core/storage/key_value_stores.dart';
import '../../domain/entities/live_workout.dart';
import '../../domain/entities/route_point.dart';
import '../../domain/entities/workout.dart';
import '../../domain/enums/distance_unit.dart';
import '../../domain/enums/pool_length.dart';
import '../../domain/enums/workout_phase.dart';
import '../../domain/params/start_workout_params.dart';
import '../../domain/repositories/workout_repository.dart';
import '../data_sources/local/workout_location_data_source.dart';
import '../data_sources/local/workout_sensor_data_source.dart';
import '../helpers/exercise_failure_mapper.dart';
import '../helpers/route_math.dart';
import '../models/workout_model.dart';

@LazySingleton(as: IWorkoutRepository)
class WorkoutRepositoryImpl implements IWorkoutRepository {
  WorkoutRepositoryImpl({
    required IPreferencesStore preferences,
    required WorkoutLocationDataSource location,
    required WorkoutSensorDataSource sensors,
    @ignoreParam Duration tick = const Duration(seconds: 1),
    @ignoreParam DateTime Function() now = DateTime.now,
  }) : _location = location,
       _sensors = sensors,
       _tick = tick,
       _now = now,
       _store = JsonCollectionStore<WorkoutModel>(
         store: preferences,
         key: storageKey,
         idOf: (model) => model.id,
         toJson: (model) => model.toJson(),
         fromJson: WorkoutModel.fromJson,
       );

  static const String storageKey = 'exercise.workouts';
  static const int maxStoredPoints = 500;

  final WorkoutLocationDataSource _location;
  final WorkoutSensorDataSource _sensors;
  final Duration _tick;
  final DateTime Function() _now;
  final JsonCollectionStore<WorkoutModel> _store;

  final BehaviorSubject<LiveWorkout?> _live = BehaviorSubject.seeded(null);
  final StreamController<List<Workout>> _changes =
      StreamController<List<Workout>>.broadcast();

  final List<RoutePoint> _route = [];
  final List<double> _cumulativeMeters = [];
  final List<int> _pointSeconds = [];
  final List<int> _heartSamples = [];

  Timer? _timer;
  final List<StreamSubscription<Object?>> _subscriptions = [];
  Workout? _pending;
  RoutePoint? _previousPoint;
  double _routeMeters = 0;
  int? _firstSteps;
  int _weightKg = 70;

  @override
  Stream<LiveWorkout?> get live => _live.stream;

  @override
  LiveWorkout? get currentLive => _live.value;

  @override
  Stream<List<Workout>> get changes => _changes.stream;

  ResultFuture<T> _guarded<T>(
    Future<T> Function() body, {
    String? fallbackKey,
  }) async {
    final result = await guard(body);
    return result.mapLeft(
      (Failure failure) =>
          ExerciseFailureMapper.map(failure: failure, fallbackKey: fallbackKey),
    );
  }

  @override
  ResultFuture<List<Workout>> getWorkouts() => _guarded(_readSaved);

  @override
  ResultFuture<Workout> getWorkout({required String id}) =>
      _guarded(() => _find(id: id));

  @override
  ResultFuture<LiveWorkout> startWorkout({
    required StartWorkoutParams params,
  }) => _guarded(() async {
    final running = _live.value;
    if (running != null) {
      return running;
    }
    _release();
    _weightKg = params.weightKg;
    final sport = params.sport;
    final started = LiveWorkout(
      sport: sport,
      startedAt: _now(),
      seconds: 0,
      phase: WorkoutPhase.running,
      meters: 0,
      steps: 0,
      calories: 0,
      locating: sport.hasRoute,
    );
    _live.add(started);
    _timer = Timer.periodic(_tick, (_) => _onTick());
    if (sport.hasRoute) {
      _subscriptions.add(
        _location.track().listen(_onPoint, onError: _onLocationError),
      );
    }
    if (sport.tracksHeart) {
      _subscriptions.add(
        _sensors.heartRates().listen(_onHeartRate, onError: _onSensorError),
      );
    }
    if (sport.hasSteps) {
      _subscriptions.add(
        _sensors.stepTotals().listen(_onStepTotal, onError: _onSensorError),
      );
    }
    return started;
  }, fallbackKey: LocaleKeys.features_exercise_errors_startFailed);

  @override
  ResultFuture<LiveWorkout> togglePause() => _guarded(() async {
    final current = _requireLive();
    if (!current.isPaused) {
      _previousPoint = null;
    }
    return _publish(
      current.copyWith(
        phase: current.isPaused ? WorkoutPhase.running : WorkoutPhase.paused,
      ),
    );
  });

  @override
  ResultFuture<LiveWorkout> changeLaps({required int delta}) =>
      _guarded(() async {
        final current = _requireLive();
        if (!current.sport.countsLaps) {
          return current;
        }
        final laps = current.laps + delta < 0 ? 0 : current.laps + delta;
        return _publish(
          current.copyWith(
            laps: laps,
            meters: (laps * current.pool.meters).toDouble(),
          ),
        );
      });

  @override
  ResultFuture<LiveWorkout> setPoolLength({required PoolLength pool}) =>
      _guarded(() async {
        final current = _requireLive();
        if (!current.sport.countsLaps) {
          return current;
        }
        return _publish(
          current.copyWith(
            pool: pool,
            meters: (current.laps * pool.meters).toDouble(),
          ),
        );
      });

  @override
  ResultFuture<Workout> finishWorkout() => _guarded(() async {
    final current = _requireLive();
    if (!current.canFinish) {
      throw const ValidationException(
        statusCode: ExerciseFailureMapper.tooShortStatus,
        debugMessage: 'Workout is shorter than one second',
      );
    }
    _release();
    final hasHeart = _heartSamples.isNotEmpty;
    final finished = Workout(
      id: current.startedAt.microsecondsSinceEpoch.toString(),
      sport: current.sport,
      startedAt: current.startedAt,
      seconds: current.seconds,
      meters: current.meters,
      steps: current.steps,
      calories: current.calories,
      saved: false,
      heartAverage: hasHeart
          ? (_heartSamples.reduce((a, b) => a + b) / _heartSamples.length)
                .round()
          : null,
      heartHigh: hasHeart
          ? _heartSamples.reduce((a, b) => a > b ? a : b)
          : null,
      laps: current.laps,
      pool: current.pool,
      route: RouteMath.downsample(points: _route, limit: maxStoredPoints),
      kilometreSplits: _splitsFor(unit: DistanceUnit.kilometres),
      mileSplits: _splitsFor(unit: DistanceUnit.miles),
    );
    _pending = finished;
    _clearSession();
    _live.add(null);
    return finished;
  });

  @override
  ResultFuture<Workout> saveWorkout({required String id}) =>
      _guarded(() => _persist(id: id));

  @override
  ResultFuture<Workout> shareToStrava({required String id}) =>
      _guarded(() => _persist(id: id));

  @override
  ResultFuture<Workout> updateWorkout({required Workout workout}) =>
      _guarded(() async {
        await _stored(id: workout.id);
        await _store.upsert(item: WorkoutModel.fromEntity(workout));
        _changes.add(await _readSaved());
        return workout;
      });

  @override
  ResultFuture<void> deleteWorkout({required String id}) => _guarded(() async {
    if (!await _store.delete(id: id)) {
      throw NotFoundException(debugMessage: 'Workout $id');
    }
    _changes.add(await _readSaved());
  });

  LiveWorkout _requireLive() {
    final current = _live.value;
    if (current == null) {
      throw const UnknownException(debugMessage: 'No workout is running');
    }
    return current;
  }

  LiveWorkout _publish(LiveWorkout next) {
    _live.add(next);
    return next;
  }

  void _onTick() {
    final current = _live.value;
    if (current == null || current.isPaused) {
      return;
    }
    final seconds = current.seconds + 1;
    _publish(
      current.copyWith(
        seconds: seconds,
        calories: _caloriesFor(current: current, seconds: seconds),
      ),
    );
  }

  void _onPoint(RoutePoint point) {
    final current = _live.value;
    if (current == null) {
      return;
    }
    final previous = _previousPoint;
    if (!current.isPaused && previous != null) {
      _routeMeters += RouteMath.distance(from: previous, to: point);
    }
    _previousPoint = current.isPaused ? null : point;
    _route.add(point);
    _cumulativeMeters.add(_routeMeters);
    _pointSeconds.add(current.seconds);
    _publish(
      current.copyWith(
        meters: _routeMeters,
        route: List<RoutePoint>.of(_route),
        locating: false,
      ),
    );
  }

  void _onHeartRate(int bpm) {
    final current = _live.value;
    if (current == null) {
      return;
    }
    _heartSamples.add(bpm);
    _publish(current.copyWith(heartRate: bpm));
  }

  void _onStepTotal(int total) {
    final current = _live.value;
    if (current == null) {
      return;
    }
    final first = _firstSteps ??= total;
    _publish(current.copyWith(steps: total < first ? 0 : total - first));
  }

  void _onLocationError(Object error, StackTrace stackTrace) {
    AppLogger.warning(
      'Workout location unavailable',
      error: error,
      stackTrace: stackTrace,
      name: 'Exercise',
    );
    final current = _live.value;
    if (current != null) {
      _publish(current.copyWith(locating: true));
    }
  }

  void _onSensorError(Object error, StackTrace stackTrace) {
    AppLogger.warning(
      'Workout sensor unavailable',
      error: error,
      stackTrace: stackTrace,
      name: 'Exercise',
    );
  }

  int _caloriesFor({required LiveWorkout current, required int seconds}) =>
      (current.sport.met * _weightKg * seconds / 3600).round();

  List<int> _splitsFor({required DistanceUnit unit}) => RouteMath.splits(
    cumulativeMeters: _cumulativeMeters,
    seconds: _pointSeconds,
    unitMeters: unit.meters,
  );

  void _release() {
    _timer?.cancel();
    _timer = null;
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    _subscriptions.clear();
  }

  void _clearSession() {
    _route.clear();
    _cumulativeMeters.clear();
    _pointSeconds.clear();
    _heartSamples.clear();
    _previousPoint = null;
    _routeMeters = 0;
    _firstSteps = null;
  }

  Future<List<Workout>> _readSaved() async {
    final models = await _store.readAll();
    final workouts = [for (final model in models) model.toEntity()]
      ..sort((a, b) => b.startedAt.compareTo(a.startedAt));
    return workouts;
  }

  Future<Workout> _find({required String id}) async {
    final pending = _pending;
    if (pending != null && pending.id == id) {
      return pending;
    }
    return _stored(id: id);
  }

  Future<Workout> _stored({required String id}) async {
    try {
      return (await _store.read(id: id)).toEntity();
    } on CacheMissException catch (e) {
      throw NotFoundException(debugMessage: 'Workout $id', cause: e);
    }
  }

  Future<Workout> _persist({required String id}) async {
    final found = await _find(id: id);
    final saved = found.copyWith(saved: true);
    await _store.upsert(item: WorkoutModel.fromEntity(saved));
    if (_pending?.id == id) {
      _pending = null;
    }
    _changes.add(await _readSaved());
    return saved;
  }
}
