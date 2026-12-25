import 'dart:ui' as ui;

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/app/theme/app_theme.dart';
import 'package:ultima_companion/core/error/failure.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/watch_option.dart';
import 'package:ultima_companion/features/exercise/domain/entities/route_point.dart';
import 'package:ultima_companion/features/exercise/domain/entities/workout.dart';
import 'package:ultima_companion/features/exercise/domain/enums/pool_length.dart';
import 'package:ultima_companion/features/exercise/domain/enums/sport_kind.dart';
import 'package:ultima_companion/features/exercise/domain/usecases/get_workout_use_case.dart';
import 'package:ultima_companion/features/exercise/domain/usecases/save_workout_use_case.dart';
import 'package:ultima_companion/features/exercise/domain/usecases/share_workout_to_strava_use_case.dart';
import 'package:ultima_companion/features/exercise/presentation/bloc/workout_cubit.dart';
import 'package:ultima_companion/features/exercise/presentation/views/screens/workout_screen.dart';
import 'package:ultima_companion/features/exercise/presentation/views/widgets/workout/widgets_exports.dart';
import 'package:ultima_companion/features/watch_settings/domain/usecases/read_watch_option_use_case.dart';
import 'package:ultima_companion/features/watch_settings/domain/usecases/read_watch_units_use_case.dart';

import '../../../helpers/workout_manage_mocks.dart';
import '../../helpers/test_app.dart';

class _Get extends Mock implements GetWorkoutUseCase {}

class _Save extends Mock implements SaveWorkoutUseCase {}

class _Share extends Mock implements ShareWorkoutToStravaUseCase {}

class _Option extends Mock implements ReadWatchOptionUseCase {}

class _Units extends Mock implements ReadWatchUnitsUseCase {}

class _MockRouter extends Mock implements StackRouter {}

void main() {
  late _Get get;
  late _Save save;
  late _Share share;
  late _Option option;
  late _Units units;
  late MockUpdateWorkout update;
  late MockDeleteWorkout delete;
  late _MockRouter router;

  final started = DateTime.now().subtract(const Duration(minutes: 5));

  List<RoutePoint> route(int count) => [
    for (var index = 0; index < count; index++)
      RoutePoint(
        latitude: 51.5 + index * 0.0005,
        longitude: -0.12 + (index.isEven ? 0.0004 : 0),
        time: started.add(Duration(seconds: index)),
      ),
  ];

  Workout run({
    bool saved = false,
    bool shared = false,
    SportKind sport = SportKind.run,
    int seconds = 1500,
    double meters = 5200,
    int steps = 6000,
    int laps = 0,
    int? heartAverage = 150,
    int? heartHigh = 175,
    List<int> splits = const [330, 300, 310, 320, 340],
  }) => Workout(
    id: '1',
    sport: sport,
    startedAt: started,
    seconds: seconds,
    meters: meters,
    steps: steps,
    calories: 300,
    saved: saved,
    sharedToStrava: shared,
    heartAverage: heartAverage,
    heartHigh: heartHigh,
    laps: laps,
    route: sport.hasRoute ? route(8) : const [],
    kilometreSplits: splits,
  );

  setUpAll(() {
    loadTestTranslations();
    registerFallbackValue(PoolLength.short);
    registerFallbackValue(run());
  });

  setUp(() {
    get = _Get();
    save = _Save();
    share = _Share();
    option = _Option();
    units = _Units();
    update = MockUpdateWorkout();
    delete = MockDeleteWorkout();
    router = _MockRouter();
    when(() => router.maybePop<Object?>()).thenAnswer((_) async => true);
    when(
      () => option(option: WatchOption.profile),
    ).thenAnswer((_) async => const Right([175, 70, 30, 0]));
    when(() => units()).thenAnswer((_) async => const Right(0));
  });

  Future<WorkoutCubit> pump(
    WidgetTester tester,
    Workout workout, {
    Size size = const Size(400, 3000),
    double textScale = 1,
  }) async {
    when(() => get(id: '1')).thenAnswer((_) async => Right(workout));
    final cubit = WorkoutCubit(
      id: '1',
      getWorkout: get,
      saveWorkout: save,
      shareWorkout: share,
      updateWorkout: update,
      deleteWorkout: delete,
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
        home: StackRouterScope(
          controller: router,
          stateHash: 0,
          child: BlocProvider<WorkoutCubit>.value(
            value: cubit,
            child: const WorkoutScreen(id: '1'),
          ),
        ),
      ),
    );
    await cubit.load();
    await tester.pumpAndSettle();
    return cubit;
  }

  Finder key(String id) => find.byKey(Key(id));

  Finder inside(String id, Finder matching) =>
      find.descendant(of: key(id), matching: matching);

  testWidgets('a run shows the map hero with distance and the splits', (
    tester,
  ) async {
    await pump(tester, run());

    expect(find.text('Running'), findsOneWidget);
    expect(key('workout_hero'), findsOneWidget);
    expect(key('workout_map'), findsOneWidget);
    expect(inside('workout_hero', find.text('5.20')), findsOneWidget);
    expect(inside('workout_hero', find.text('km')), findsOneWidget);
    expect(key('workout_time'), findsOneWidget);
    expect(key('workout_pace'), findsOneWidget);
    expect(key('workout_steps'), findsOneWidget);
    expect(key('workout_calories'), findsOneWidget);
    expect(find.byType(WorkoutSplitRow), findsNWidgets(5));
    expect(inside('workout_splits', find.text('Fastest')), findsOneWidget);
  });

  testWidgets('only the fastest split gets the star and the solid bar', (
    tester,
  ) async {
    await pump(tester, run());

    final rows = tester
        .widgetList<WorkoutSplitRow>(find.byType(WorkoutSplitRow))
        .toList();
    expect(rows.where((row) => row.best).map((row) => row.index), [1]);
    expect(rows[3].share, closeTo(320 / 340, 0.001));
    expect(
      find.descendant(
        of: find.byType(WorkoutSplitRow),
        matching: find.byType(FilledGlyph),
      ),
      findsOneWidget,
    );
    expect(find.text('5:00'), findsOneWidget);
  });

  testWidgets('the heart card shows average, highest and the zone', (
    tester,
  ) async {
    await pump(tester, run());

    expect(key('workout_heart_card'), findsOneWidget);
    expect(find.text('150 avg', findRichText: true), findsOneWidget);
    expect(find.text('175 max', findRichText: true), findsOneWidget);
    expect(inside('workout_heart_card', find.text('Aerobic')), findsOneWidget);
  });

  testWidgets('without heart data there is no heart card', (tester) async {
    await pump(tester, run(heartAverage: null, heartHigh: null));

    expect(key('workout_heart_card'), findsNothing);
  });

  testWidgets('swimming shows the pool picture with the laps chip', (
    tester,
  ) async {
    await pump(
      tester,
      run(
        sport: SportKind.swim,
        laps: 30,
        meters: 750,
        steps: 0,
        splits: const [],
      ),
    );

    expect(find.byType(PoolPicture), findsOneWidget);
    expect(find.text('30'), findsOneWidget);
    expect(find.text('laps × 25 m'), findsOneWidget);
    expect(key('workout_map'), findsNothing);
    expect(key('workout_splits'), findsNothing);
    expect(key('workout_distance'), findsOneWidget);
    expect(key('workout_steps'), findsNothing);
  });

  testWidgets('free training shows the time ring and no time tile', (
    tester,
  ) async {
    await pump(
      tester,
      run(sport: SportKind.free, steps: 0, meters: 0, splits: const []),
    );

    expect(find.byType(WorkoutRingHero), findsOneWidget);
    expect(inside('workout_hero', find.text('25:00')), findsOneWidget);
    expect(key('workout_time'), findsNothing);
    expect(key('workout_calories'), findsOneWidget);
  });

  testWidgets('an unsaved workout offers Save and moves to Saved', (
    tester,
  ) async {
    when(() => save(id: '1')).thenAnswer((_) async => Right(run(saved: true)));
    await pump(tester, run());
    expect(
      inside('workout_saved_chip', find.text('Not saved')),
      findsOneWidget,
    );
    expect(find.text('Save workout'), findsOneWidget);

    await tester.tap(key('workout_save_button'));
    await tester.pumpAndSettle();

    verify(() => save(id: '1')).called(1);
    expect(inside('workout_saved_chip', find.text('Saved')), findsOneWidget);
    expect(find.text('Not saved'), findsNothing);
    expect(find.text('Workout saved on this phone'), findsOneWidget);
    final button = tester.widget<OutlinedButton>(key('workout_save_button'));
    expect(button.onPressed, isNull);
    expect(inside('workout_save_button', find.text('Saved')), findsOneWidget);
  });

  testWidgets('a failed save says so and keeps Save available', (tester) async {
    when(
      () => save(id: '1'),
    ).thenAnswer((_) async => const Left(Failure.unknown()));
    await pump(tester, run());

    await tester.tap(key('workout_save_button'));
    await tester.pumpAndSettle();

    expect(find.text('Could not save this workout'), findsOneWidget);
    expect(find.text('Save workout'), findsOneWidget);
    expect(
      inside('workout_saved_chip', find.text('Not saved')),
      findsOneWidget,
    );
  });

  testWidgets('Strava saves the workout and says the upload comes later', (
    tester,
  ) async {
    when(() => share(id: '1')).thenAnswer((_) async => Right(run(saved: true)));
    await pump(tester, run());
    expect(
      inside('workout_strava_button', find.text('Save to Strava')),
      findsOneWidget,
    );

    await tester.tap(key('workout_strava_button'));
    await tester.pumpAndSettle();

    verify(() => share(id: '1')).called(1);
    expect(
      find.text('Strava upload arrives in a later update'),
      findsOneWidget,
    );
    expect(inside('workout_saved_chip', find.text('Saved')), findsOneWidget);
  });

  testWidgets('a shared workout disables the Strava button', (tester) async {
    await pump(tester, run(saved: true, shared: true));

    expect(
      inside('workout_strava_button', find.text('Saved to Strava')),
      findsOneWidget,
    );
    final button = tester.widget<FilledButton>(key('workout_strava_button'));
    expect(button.onPressed, isNull);
  });

  testWidgets('a workout that cannot be found offers a retry', (tester) async {
    when(() => get(id: '1')).thenAnswer(
      (_) async =>
          const Left(Failure(messageKey: 'features.exercise.toast.notFound')),
    );
    final cubit = WorkoutCubit(
      id: '1',
      getWorkout: get,
      saveWorkout: save,
      shareWorkout: share,
      updateWorkout: update,
      deleteWorkout: delete,
      readOption: option,
      readUnits: units,
    );
    addTearDown(cubit.close);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: BlocProvider<WorkoutCubit>.value(
          value: cubit,
          child: const WorkoutScreen(id: '1'),
        ),
      ),
    );
    await cubit.load();
    await tester.pumpAndSettle();

    expect(find.text('Workout not found'), findsOneWidget);
    expect(key('workout_error'), findsOneWidget);

    when(() => get(id: '1')).thenAnswer((_) async => Right(run()));
    await tester.tap(key('workout_error_action'));
    await tester.pumpAndSettle();

    expect(key('workout_hero'), findsOneWidget);
  });

  testWidgets('every control and card carries its identifier', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester, run());

    for (final id in [
      'workout_back',
      'workout_title',
      'workout_saved_chip',
      'workout_hero',
      'workout_heart_card',
      'workout_splits',
      'workout_save_button',
      'workout_strava_button',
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

  testWidgets('the splits and heart card are described for assistive tech', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pump(tester, run());

    expect(
      tester.getSemantics(key('workout_splits')).label,
      'Splits per km: 5:30, 5:00, 5:10, 5:20, 5:40. Fastest is km 2, 5:00.',
    );
    expect(
      tester.getSemantics(key('workout_heart_card')).label,
      'Average heart rate 150 bpm, highest 175 bpm. Average is zone 3, Aerobic.',
    );
    handle.dispose();
  });

  testWidgets('a run fits a small phone with large text', (tester) async {
    await pump(tester, run(), size: const Size(320, 640), textScale: 2);

    for (var scroll = 0; scroll < 10; scroll++) {
      await tester.drag(find.byType(ListView), const Offset(0, -400));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });

  group('RouteMapPainter', () {
    void paint({
      required List<RoutePoint> points,
      BoxFit fit = BoxFit.cover,
      bool showHead = true,
      Size size = const Size(300, 160),
    }) {
      final recorder = ui.PictureRecorder();
      RouteMapPainter(
        points: points,
        fit: fit,
        showHead: showHead,
        line: Colors.orange,
      ).paint(Canvas(recorder), size);
      recorder.endRecording().dispose();
    }

    test('paints the street map with no points', () {
      expect(() => paint(points: const []), returnsNormally);
    });

    test('paints one point as a start dot', () {
      expect(() => paint(points: route(1)), returnsNormally);
    });

    test('paints a route in both fit modes and without the head', () {
      expect(() => paint(points: route(40)), returnsNormally);
      expect(
        () => paint(points: route(40), fit: BoxFit.contain, showHead: false),
        returnsNormally,
      );
    });

    test('paints a route in a very small box', () {
      expect(
        () => paint(points: route(10), size: const Size(20, 10)),
        returnsNormally,
      );
      expect(() => paint(points: route(10), size: Size.zero), returnsNormally);
    });

    test('paints points that share one coordinate', () {
      final flat = [
        for (var index = 0; index < 5; index++)
          RoutePoint(latitude: 10, longitude: 20, time: started),
      ];
      expect(() => paint(points: flat), returnsNormally);
    });

    test('repaints when the route grows or the colour changes', () {
      final base = RouteMapPainter(
        points: route(3),
        fit: BoxFit.cover,
        showHead: true,
        line: Colors.orange,
      );

      expect(
        base.shouldRepaint(
          RouteMapPainter(
            points: route(3),
            fit: BoxFit.cover,
            showHead: true,
            line: Colors.orange,
          ),
        ),
        isFalse,
      );
      expect(
        base.shouldRepaint(
          RouteMapPainter(
            points: route(4),
            fit: BoxFit.cover,
            showHead: true,
            line: Colors.orange,
          ),
        ),
        isTrue,
      );
      expect(
        base.shouldRepaint(
          RouteMapPainter(
            points: route(3),
            fit: BoxFit.cover,
            showHead: true,
            line: Colors.blue,
          ),
        ),
        isTrue,
      );
    });
  });

  group('editing and deleting', () {
    testWidgets('a workout that is not saved offers neither', (tester) async {
      await pump(tester, run());

      expect(key('workout_edit_button'), findsNothing);
      expect(key('workout_delete_button'), findsNothing);
    });

    testWidgets('saving an edit stores the new values and shows them', (
      tester,
    ) async {
      when(() => update(workout: any(named: 'workout'))).thenAnswer(
        (invocation) async =>
            Right(invocation.namedArguments[#workout] as Workout),
      );
      await pump(tester, run(saved: true));
      await tester.tap(key('workout_edit_button'));
      await tester.pumpAndSettle();
      await tester.enterText(key('workout_edit_calories'), '410');
      await tester.enterText(key('workout_edit_minutes'), '30');
      await tester.tap(key('workout_edit_save'));
      await tester.pumpAndSettle();

      final sent =
          verify(
                () => update(workout: captureAny(named: 'workout')),
              ).captured.single
              as Workout;
      expect([sent.calories, sent.seconds], [410, 1800]);
      expect(sent.kilometreSplits, isEmpty);
      expect(find.text('Workout updated'), findsOneWidget);
      expect(find.text('410 kcal'), findsOneWidget);
    });

    testWidgets('an invalid time is refused in the sheet', (tester) async {
      await pump(tester, run(saved: true));
      await tester.tap(key('workout_edit_button'));
      await tester.pumpAndSettle();
      await tester.enterText(key('workout_edit_minutes'), '0');
      await tester.enterText(key('workout_edit_seconds'), '0');
      await tester.tap(key('workout_edit_save'));
      await tester.pumpAndSettle();

      expect(key('workout_edit_error'), findsOneWidget);
      verifyNever(() => update(workout: any(named: 'workout')));
    });

    testWidgets('deleting asks first, then removes and leaves the screen', (
      tester,
    ) async {
      when(() => delete(id: '1')).thenAnswer((_) async => const Right(null));
      await pump(tester, run(saved: true));
      await tester.tap(key('workout_delete_button'));
      await tester.pumpAndSettle();

      expect(find.text('Delete this workout?'), findsOneWidget);
      verifyNever(() => delete(id: any(named: 'id')));
      await tester.tap(key('workout_delete_confirm'));
      await tester.pumpAndSettle();

      verify(() => delete(id: '1')).called(1);
      verify(() => router.maybePop<Object?>()).called(1);
      expect(find.text('Workout deleted'), findsOneWidget);
    });

    testWidgets('backing out of the delete keeps the workout', (tester) async {
      await pump(tester, run(saved: true));
      await tester.tap(key('workout_delete_button'));
      await tester.pumpAndSettle();
      await tester.tap(key('workout_delete_cancel'));
      await tester.pumpAndSettle();

      verifyNever(() => delete(id: any(named: 'id')));
      expect(key('workout_hero'), findsOneWidget);
    });

    testWidgets('a failed delete stays on the screen and says so', (
      tester,
    ) async {
      when(
        () => delete(id: '1'),
      ).thenAnswer((_) async => const Left(Failure.unknown()));
      await pump(tester, run(saved: true));
      await tester.tap(key('workout_delete_button'));
      await tester.pumpAndSettle();
      await tester.tap(key('workout_delete_confirm'));
      await tester.pumpAndSettle();

      expect(find.text('Could not delete this workout'), findsOneWidget);
      verifyNever(() => router.maybePop<Object?>());
    });
  });
}
