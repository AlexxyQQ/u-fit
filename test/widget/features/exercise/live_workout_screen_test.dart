import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/app/theme/app_theme.dart';
import 'package:ultima_companion/core/error/failure.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/watch_option.dart';
import 'package:ultima_companion/features/exercise/domain/entities/live_workout.dart';
import 'package:ultima_companion/features/exercise/domain/enums/pool_length.dart';
import 'package:ultima_companion/features/exercise/domain/enums/sport_kind.dart';
import 'package:ultima_companion/features/exercise/domain/enums/workout_phase.dart';
import 'package:ultima_companion/features/exercise/domain/usecases/change_workout_laps_use_case.dart';
import 'package:ultima_companion/features/exercise/domain/usecases/finish_workout_use_case.dart';
import 'package:ultima_companion/features/exercise/domain/usecases/observe_live_workout_use_case.dart';
import 'package:ultima_companion/features/exercise/domain/usecases/set_pool_length_use_case.dart';
import 'package:ultima_companion/features/exercise/domain/usecases/toggle_workout_pause_use_case.dart';
import 'package:ultima_companion/features/exercise/presentation/bloc/live_workout_cubit.dart';
import 'package:ultima_companion/features/exercise/presentation/views/screens/live_workout_screen.dart';
import 'package:ultima_companion/features/watch_connection/presentation/bloc/watch_connection_bloc.dart';
import 'package:ultima_companion/features/watch_settings/domain/usecases/read_watch_option_use_case.dart';
import 'package:ultima_companion/features/watch_settings/domain/usecases/read_watch_units_use_case.dart';

import '../../helpers/test_app.dart';

class _Watch extends MockBloc<WatchConnectionEvent, WatchConnectionState>
    implements WatchConnectionBloc {}

class _Observe extends Mock implements ObserveLiveWorkoutUseCase {}

class _Toggle extends Mock implements ToggleWorkoutPauseUseCase {}

class _Laps extends Mock implements ChangeWorkoutLapsUseCase {}

class _Pool extends Mock implements SetPoolLengthUseCase {}

class _Finish extends Mock implements FinishWorkoutUseCase {}

class _Option extends Mock implements ReadWatchOptionUseCase {}

class _Units extends Mock implements ReadWatchUnitsUseCase {}

void main() {
  late _Watch watch;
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
    int? heartRate,
    int laps = 0,
  }) => LiveWorkout(
    sport: sport,
    startedAt: DateTime(2026, 12, 22, 8),
    seconds: seconds,
    phase: phase,
    meters: meters,
    steps: 1200,
    calories: 100,
    heartRate: heartRate,
    laps: laps,
  );

  setUpAll(() {
    loadTestTranslations();
    registerFallbackValue(PoolLength.short);
  });

  setUp(() {
    watch = _Watch();
    observe = _Observe();
    toggle = _Toggle();
    laps = _Laps();
    pool = _Pool();
    finish = _Finish();
    stream = StreamController<LiveWorkout?>();
    addTearDown(() => unawaited(stream.close()));
    option = _Option();
    units = _Units();
    when(() => watch.state).thenReturn(const WatchConnectionState());
    when(() => observe()).thenAnswer((_) => stream.stream);
    when(
      () => option(option: WatchOption.profile),
    ).thenAnswer((_) async => const Right([175, 70, 25, 0]));
    when(() => units()).thenAnswer((_) async => const Right(0));
  });

  Future<LiveWorkoutCubit> pump(
    WidgetTester tester,
    LiveWorkout initial, {
    Size size = const Size(400, 1200),
    double textScale = 1,
  }) async {
    when(() => observe.current).thenReturn(initial);
    final cubit = LiveWorkoutCubit(
      observeLive: observe,
      togglePause: toggle,
      changeLaps: laps,
      setPoolLength: pool,
      finishWorkout: finish,
      readOption: option,
      readUnits: units,
    );
    addTearDown(cubit.close);
    await tester.binding.setSurfaceSize(size);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            disableAnimations: true,
            textScaler: TextScaler.linear(textScale),
          ),
          child: child!,
        ),
        home: MultiBlocProvider(
          providers: [
            BlocProvider<LiveWorkoutCubit>.value(value: cubit),
            BlocProvider<WatchConnectionBloc>.value(value: watch),
          ],
          child: const LiveWorkoutScreen(),
        ),
      ),
    );
    await cubit.start();
    await tester.pumpAndSettle();
    return cubit;
  }

  Finder key(String id) => find.byKey(Key(id));

  testWidgets('a run shows the time, map, heart card and four stats', (
    tester,
  ) async {
    await pump(tester, live());

    expect(find.text('Running'), findsNWidgets(2));
    expect(find.text('1:05'), findsOneWidget);
    expect(key('live_workout_map'), findsOneWidget);
    expect(key('live_workout_dial'), findsNothing);
    expect(key('live_workout_heart_card'), findsOneWidget);
    for (final id in [
      'live_workout_distance',
      'live_workout_pace',
      'live_workout_steps',
      'live_workout_calories',
    ]) {
      expect(key(id), findsOneWidget);
    }
    expect(find.text('Waiting for GPS'), findsOneWidget);
    expect(find.text('1.00 km', findRichText: true), findsOneWidget);
    expect(find.text('1:05 /km', findRichText: true), findsOneWidget);
    expect(find.text('100 kcal', findRichText: true), findsOneWidget);
  });

  testWidgets('steps show a dash until the watch is ready', (tester) async {
    await pump(tester, live());

    final steps = find.descendant(
      of: key('live_workout_steps'),
      matching: find.text('—'),
    );
    expect(steps, findsOneWidget);
  });

  testWidgets('heart rate fills the zone chip and the bpm', (tester) async {
    await pump(tester, live(heartRate: 150));

    expect(find.text('150'), findsOneWidget);
    expect(find.text('Aerobic'), findsOneWidget);
    expect(find.text('Connect watch'), findsNothing);
  });

  testWidgets('no heart rate asks to connect the watch', (tester) async {
    await pump(tester, live());

    expect(find.text('Connect watch'), findsOneWidget);
    expect(find.text('bpm'), findsOneWidget);
  });

  testWidgets('swimming shows the dial, pool chips, laps and three stats', (
    tester,
  ) async {
    await pump(tester, live(sport: SportKind.swim, meters: 50, laps: 2));

    expect(key('live_workout_dial'), findsOneWidget);
    expect(key('live_workout_map'), findsNothing);
    expect(key('live_workout_heart_card'), findsNothing);
    expect(key('live_workout_pool_25'), findsOneWidget);
    expect(key('live_workout_pool_50'), findsOneWidget);
    expect(key('live_workout_lap_remove'), findsOneWidget);
    expect(key('live_workout_lap_add'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(key('live_workout_distance'), findsOneWidget);
    expect(key('live_workout_pace'), findsOneWidget);
    expect(key('live_workout_calories'), findsOneWidget);
    expect(key('live_workout_steps'), findsNothing);
  });

  testWidgets('the plus button adds a lap', (tester) async {
    when(
      () => laps(delta: any(named: 'delta')),
    ).thenAnswer((_) async => Right(live(sport: SportKind.swim, laps: 3)));
    await pump(tester, live(sport: SportKind.swim, laps: 2));

    await tester.tap(key('live_workout_lap_add'));
    await tester.pumpAndSettle();

    verify(() => laps(delta: 1)).called(1);
    expect(find.text('3'), findsOneWidget);
  });

  testWidgets('the minus button removes a lap', (tester) async {
    when(
      () => laps(delta: any(named: 'delta')),
    ).thenAnswer((_) async => Right(live(sport: SportKind.swim, laps: 1)));
    await pump(tester, live(sport: SportKind.swim, laps: 2));

    await tester.tap(key('live_workout_lap_remove'));
    await tester.pumpAndSettle();

    verify(() => laps(delta: -1)).called(1);
  });

  testWidgets('a pool chip sets the pool length', (tester) async {
    when(
      () => pool(pool: any(named: 'pool')),
    ).thenAnswer((_) async => Right(live(sport: SportKind.swim)));
    await pump(tester, live(sport: SportKind.swim));

    await tester.tap(key('live_workout_pool_50'));
    await tester.pumpAndSettle();

    verify(() => pool(pool: PoolLength.long)).called(1);
  });

  testWidgets('free training shows the dial, heart card and one stat', (
    tester,
  ) async {
    await pump(tester, live(sport: SportKind.free));

    expect(key('live_workout_dial'), findsOneWidget);
    expect(key('live_workout_heart_card'), findsOneWidget);
    expect(key('live_workout_calories'), findsOneWidget);
    expect(key('live_workout_distance'), findsNothing);
    expect(key('live_workout_pace'), findsNothing);
    expect(key('live_workout_steps'), findsNothing);
    expect(key('live_workout_map'), findsNothing);
  });

  testWidgets('pausing changes the button to Resume and the chip to Paused', (
    tester,
  ) async {
    when(
      () => toggle(),
    ).thenAnswer((_) async => Right(live(phase: WorkoutPhase.paused)));
    await pump(tester, live());
    expect(
      find.descendant(
        of: key('live_workout_pause_button'),
        matching: find.text('Pause'),
      ),
      findsOneWidget,
    );

    await tester.tap(key('live_workout_pause_button'));
    await tester.pumpAndSettle();

    verify(() => toggle()).called(1);
    expect(
      find.descendant(
        of: key('live_workout_pause_button'),
        matching: find.text('Resume'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: key('live_workout_state'),
        matching: find.text('Paused'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('End & save at zero seconds explains and does not finish', (
    tester,
  ) async {
    await pump(tester, live(seconds: 0));

    await tester.tap(key('live_workout_finish_button'));
    await tester.pumpAndSettle();

    expect(find.text('Let the timer reach 0:01 before saving'), findsOneWidget);
    verifyNever(() => finish());
  });

  testWidgets('a failed finish keeps the session and says so', (tester) async {
    when(() => finish()).thenAnswer((_) async => const Left(Failure.unknown()));
    await pump(tester, live());

    await tester.tap(key('live_workout_finish_button'));
    await tester.pumpAndSettle();

    expect(
      find.text('Workout could not be saved. It is still running.'),
      findsOneWidget,
    );
    expect(key('live_workout_finish_button'), findsOneWidget);
  });

  testWidgets('a pushed live update refreshes the time', (tester) async {
    await pump(tester, live());

    stream.add(live(seconds: 3725));
    await tester.pumpAndSettle();

    expect(find.text('1:02:05'), findsOneWidget);
  });

  testWidgets('every control carries its semantics identifier', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester, live(heartRate: 100));

    for (final id in [
      'live_workout_title',
      'live_workout_state',
      'live_workout_time',
      'live_workout_map',
      'live_workout_heart_card',
      'live_workout_zone',
      'live_workout_distance',
      'live_workout_finish_button',
      'live_workout_pause_button',
    ]) {
      expect(key(id), findsOneWidget, reason: id);
      expect(
        find.byWidgetPredicate(
          (widget) => widget is Semantics && widget.properties.identifier == id,
        ),
        findsOneWidget,
        reason: id,
      );
    }
    handle.dispose();
  });

  testWidgets('the heart card is described for assistive tech', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester, live(heartRate: 100));

    expect(
      tester.getSemantics(key('live_workout_heart_card')).label,
      'Heart rate 100 bpm, zone 1, Warm up',
    );
    handle.dispose();
  });

  testWidgets('swim controls fit a small phone with large text', (
    tester,
  ) async {
    await pump(
      tester,
      live(sport: SportKind.swim, laps: 12),
      size: const Size(320, 600),
      textScale: 2,
    );

    expect(tester.takeException(), isNull);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('a run fits a small phone with large text', (tester) async {
    await pump(
      tester,
      live(heartRate: 150),
      size: const Size(320, 600),
      textScale: 2,
    );

    expect(tester.takeException(), isNull);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
