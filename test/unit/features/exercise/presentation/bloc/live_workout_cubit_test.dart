import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/core/error/failure.dart';
import 'package:ultima_companion/core/presentation/design/enums/heart_zone.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/watch_option.dart';
import 'package:ultima_companion/features/exercise/domain/entities/live_workout.dart';
import 'package:ultima_companion/features/exercise/domain/entities/workout.dart';
import 'package:ultima_companion/features/exercise/domain/enums/distance_unit.dart';
import 'package:ultima_companion/features/exercise/domain/enums/pool_length.dart';
import 'package:ultima_companion/features/exercise/domain/enums/sport_kind.dart';
import 'package:ultima_companion/features/exercise/domain/enums/workout_phase.dart';
import 'package:ultima_companion/features/exercise/domain/usecases/change_workout_laps_use_case.dart';
import 'package:ultima_companion/features/exercise/domain/usecases/finish_workout_use_case.dart';
import 'package:ultima_companion/features/exercise/domain/usecases/observe_live_workout_use_case.dart';
import 'package:ultima_companion/features/exercise/domain/usecases/set_pool_length_use_case.dart';
import 'package:ultima_companion/features/exercise/domain/usecases/toggle_workout_pause_use_case.dart';
import 'package:ultima_companion/features/exercise/presentation/bloc/live_workout_cubit.dart';
import 'package:ultima_companion/features/watch_settings/domain/usecases/read_watch_option_use_case.dart';
import 'package:ultima_companion/features/watch_settings/domain/usecases/read_watch_units_use_case.dart';

import '../../../../../widget/helpers/test_app.dart';

class _Observe extends Mock implements ObserveLiveWorkoutUseCase {}

class _Toggle extends Mock implements ToggleWorkoutPauseUseCase {}

class _Laps extends Mock implements ChangeWorkoutLapsUseCase {}

class _Pool extends Mock implements SetPoolLengthUseCase {}

class _Finish extends Mock implements FinishWorkoutUseCase {}

class _Option extends Mock implements ReadWatchOptionUseCase {}

class _Units extends Mock implements ReadWatchUnitsUseCase {}

void main() {
  late _Observe observe;
  late _Toggle toggle;
  late _Laps laps;
  late _Pool pool;
  late _Finish finish;
  late _Option option;
  late _Units units;
  late StreamController<LiveWorkout?> stream;

  LiveWorkout live({
    SportKind sport = SportKind.run,
    int seconds = 65,
    WorkoutPhase phase = WorkoutPhase.running,
    double meters = 1000,
    int steps = 1200,
    int calories = 100,
    int? heartRate,
    int laps = 0,
  }) => LiveWorkout(
    sport: sport,
    startedAt: DateTime(2026, 12, 22, 8),
    seconds: seconds,
    phase: phase,
    meters: meters,
    steps: steps,
    calories: calories,
    heartRate: heartRate,
    laps: laps,
  );

  final workout = Workout(
    id: '1',
    sport: SportKind.run,
    startedAt: DateTime(2026, 12, 22, 8),
    seconds: 65,
    meters: 1000,
    steps: 1200,
    calories: 100,
    saved: false,
  );

  LiveWorkoutCubit build() => LiveWorkoutCubit(
    observeLive: observe,
    togglePause: toggle,
    changeLaps: laps,
    setPoolLength: pool,
    finishWorkout: finish,
    readOption: option,
    readUnits: units,
  );

  setUpAll(() {
    loadTestTranslations();
    registerFallbackValue(PoolLength.short);
  });

  setUp(() {
    observe = _Observe();
    toggle = _Toggle();
    laps = _Laps();
    pool = _Pool();
    finish = _Finish();
    option = _Option();
    units = _Units();
    stream = StreamController<LiveWorkout?>();
    addTearDown(() => unawaited(stream.close()));
    when(() => observe.current).thenReturn(null);
    when(() => observe()).thenAnswer((_) => stream.stream);
    when(
      () => option(option: WatchOption.profile),
    ).thenAnswer((_) async => const Right([175, 70, 25, 0]));
    when(() => units()).thenAnswer((_) async => const Right(0));
  });

  test('starts from the session that is already live', () async {
    when(() => observe.current).thenReturn(live());
    final cubit = build();
    addTearDown(cubit.close);

    expect(cubit.state.live, live());
  });

  test('streams the live session into state', () async {
    final cubit = build();
    addTearDown(cubit.close);
    await cubit.start();

    stream.add(live(seconds: 3));
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state.live?.seconds, 3);

    stream.add(null);
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state.live, isNull);
    expect(cubit.state.ended, isTrue);
  });

  test('reads the age and the distance unit from the watch', () async {
    when(
      () => option(option: WatchOption.profile),
    ).thenAnswer((_) async => const Right([175, 70, 40, 0]));
    when(() => units()).thenAnswer((_) async => const Right(1));
    final cubit = build();
    addTearDown(cubit.close);
    await cubit.start();

    expect(cubit.state.age, 40);
    expect(cubit.state.unit, DistanceUnit.miles);
  });

  test('keeps the defaults when the watch cannot be read', () async {
    when(
      () => option(option: WatchOption.profile),
    ).thenAnswer((_) async => const Left(Failure.unknown()));
    when(() => units()).thenAnswer((_) async => const Left(Failure.unknown()));
    final cubit = build();
    addTearDown(cubit.close);
    await cubit.start();

    expect(cubit.state.age, 25);
    expect(cubit.state.unit, DistanceUnit.kilometres);
  });

  test('maps heart rate to a zone from the highest rate for the age', () {
    expect(LiveWorkoutState(live: live(heartRate: 100)).zone, HeartZone.warmUp);
    expect(
      LiveWorkoutState(live: live(heartRate: 120)).zone,
      HeartZone.fatBurn,
    );
    expect(
      LiveWorkoutState(live: live(heartRate: 150)).zone,
      HeartZone.aerobic,
    );
    expect(LiveWorkoutState(live: live(heartRate: 160)).zone, HeartZone.hard);
    expect(
      LiveWorkoutState(live: live(heartRate: 180)).zone,
      HeartZone.maximum,
    );
    expect(const LiveWorkoutState().zone, isNull);
  });

  test('places a heart rate on the zone scale and clamps it', () {
    const state = LiveWorkoutState();
    expect(state.zoneAt(bpm: 90), 0);
    expect(state.zoneAt(bpm: 146), closeTo(0.497, 0.001));
    expect(state.zoneAt(bpm: 195), 1);
    expect(state.zoneAt(bpm: 250), 1);
  });

  test('labels the state and the action', () {
    expect(LiveWorkoutState(live: live()).stateLabel, 'Running');
    expect(LiveWorkoutState(live: live()).actionLabel, 'Pause');
    final paused = LiveWorkoutState(live: live(phase: WorkoutPhase.paused));
    expect(paused.stateLabel, 'Paused');
    expect(paused.actionLabel, 'Resume');
  });

  test('describes the heart rate for assistive tech', () {
    expect(
      LiveWorkoutState(live: live(heartRate: 150)).heartLabel,
      'Heart rate 150 bpm, zone 3, Aerobic',
    );
    expect(
      LiveWorkoutState(live: live()).heartLabel,
      'Heart rate unavailable. Connect the watch.',
    );
  });

  test('route sports list distance, pace, steps and calories', () {
    final stats = LiveWorkoutState(live: live()).statsFor(watchReady: true);

    expect(stats.map((stat) => stat.identifier), [
      'live_workout_distance',
      'live_workout_pace',
      'live_workout_steps',
      'live_workout_calories',
    ]);
    expect(stats.map((stat) => stat.value), [
      '1.00 km',
      '1:05 /km',
      '1,200',
      '100 kcal',
    ]);
  });

  test('steps show a dash while the watch is not connected', () {
    final stats = LiveWorkoutState(live: live()).statsFor(watchReady: false);

    expect(stats[2].value, '—');
  });

  test('swimming lists distance, per 100 m and calories', () {
    final stats = LiveWorkoutState(
      live: live(sport: SportKind.swim, meters: 100, seconds: 120, laps: 4),
    ).statsFor(watchReady: true);

    expect(stats.map((stat) => stat.identifier), [
      'live_workout_distance',
      'live_workout_pace',
      'live_workout_calories',
    ]);
    expect(stats[1].value, '2:00');
  });

  test('swimming shows a dash for pace until a lap is counted', () {
    final stats = LiveWorkoutState(
      live: live(sport: SportKind.swim, meters: 0),
    ).statsFor(watchReady: true);

    expect(stats[1].value, '—');
  });

  test('free training lists only calories', () {
    final stats = LiveWorkoutState(
      live: live(sport: SportKind.free),
    ).statsFor(watchReady: true);

    expect(stats.map((stat) => stat.identifier), ['live_workout_calories']);
  });

  test('toggling pause forwards and takes the returned session', () async {
    final paused = live(phase: WorkoutPhase.paused);
    when(() => toggle()).thenAnswer((_) async => Right(paused));
    final cubit = build();
    addTearDown(cubit.close);

    await cubit.togglePause();

    verify(() => toggle()).called(1);
    expect(cubit.state.paused, isTrue);
  });

  test('a failed toggle keeps the session and reports the failure', () async {
    when(() => toggle()).thenAnswer((_) async => const Left(Failure.unknown()));
    when(() => observe.current).thenReturn(live());
    final cubit = build();
    addTearDown(cubit.close);

    await cubit.togglePause();

    expect(cubit.state.live, live());
    expect(cubit.state.failure, const Failure.unknown());
    expect(cubit.state.finishFailed, isFalse);
  });

  test('laps and pool length forward to their use cases', () async {
    when(
      () => laps(delta: any(named: 'delta')),
    ).thenAnswer((_) async => Right(live(sport: SportKind.swim, laps: 1)));
    when(
      () => pool(pool: any(named: 'pool')),
    ).thenAnswer((_) async => Right(live(sport: SportKind.swim)));
    final cubit = build();
    addTearDown(cubit.close);

    await cubit.changeLaps(delta: 1);
    await cubit.setPool(pool: PoolLength.long);

    verify(() => laps(delta: 1)).called(1);
    verify(() => pool(pool: PoolLength.long)).called(1);
  });

  test('finishing below one second keeps the failure and no result', () async {
    const tooShort = Failure(messageKey: 'features.exercise.toast.tooShort');
    when(() => finish()).thenAnswer((_) async => const Left(tooShort));
    when(() => observe.current).thenReturn(live(seconds: 0));
    final cubit = build();
    addTearDown(cubit.close);

    await cubit.finish();

    expect(cubit.state.failure, tooShort);
    expect(cubit.state.finished, isNull);
    expect(cubit.state.finishing, isFalse);
    expect(cubit.state.finishFailed, isFalse);
    expect(cubit.state.failureText, 'Let the timer reach 0:01 before saving');
  });

  test('another finish failure asks the person to try again', () async {
    when(() => finish()).thenAnswer((_) async => const Left(Failure.unknown()));
    final cubit = build();
    addTearDown(cubit.close);

    await cubit.finish();

    expect(cubit.state.finishFailed, isTrue);
    expect(
      cubit.state.failureText,
      'Workout could not be saved. It is still running.',
    );
  });

  test('finishing a session keeps the finished workout', () async {
    when(() => finish()).thenAnswer((_) async => Right(workout));
    final cubit = build();
    addTearDown(cubit.close);

    await cubit.finish();

    expect(cubit.state.finished, workout);
    expect(cubit.state.failure, isNull);
    expect(cubit.state.finishing, isFalse);
  });

  test('the screen is not closed while a finish is in flight', () {
    expect(const LiveWorkoutState(finishing: true).ended, isFalse);
    expect(const LiveWorkoutState().ended, isTrue);
  });
}
