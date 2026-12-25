import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/app/theme/app_theme.dart';
import 'package:ultima_companion/config/constants/gen/locale_keys.g.dart';
import 'package:ultima_companion/config/constants/paths/app_path.dart';
import 'package:ultima_companion/core/error/failure.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/watch_option.dart';
import 'package:ultima_companion/features/exercise/domain/entities/live_workout.dart';
import 'package:ultima_companion/features/exercise/domain/entities/workout.dart';
import 'package:ultima_companion/features/exercise/domain/enums/sport_kind.dart';
import 'package:ultima_companion/features/exercise/domain/enums/workout_phase.dart';
import 'package:ultima_companion/features/exercise/domain/params/start_workout_params.dart';
import 'package:ultima_companion/features/exercise/domain/usecases/get_workouts_use_case.dart';
import 'package:ultima_companion/features/exercise/domain/usecases/observe_live_workout_use_case.dart';
import 'package:ultima_companion/features/exercise/domain/usecases/observe_workouts_use_case.dart';
import 'package:ultima_companion/features/exercise/domain/usecases/start_workout_use_case.dart';
import 'package:ultima_companion/features/exercise/presentation/bloc/exercise_bloc.dart';
import 'package:ultima_companion/features/home/presentation/views/screens/exercise_tab_screen.dart';
import 'package:ultima_companion/features/watch_settings/domain/usecases/read_watch_option_use_case.dart';
import 'package:ultima_companion/features/watch_settings/domain/usecases/read_watch_units_use_case.dart';

import '../../../helpers/workout_manage_mocks.dart';
import '../../helpers/test_app.dart';

class _MockRouter extends Mock implements StackRouter {}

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

  final first = Workout(
    id: 'w1',
    sport: SportKind.walk,
    startedAt: DateTime(2026, 4, 10, 8),
    seconds: 2400,
    meters: 3000,
    steps: 4000,
    calories: 180,
    saved: true,
  );
  final second = Workout(
    id: 'w2',
    sport: SportKind.run,
    startedAt: DateTime(2026, 4, 12, 7, 30),
    seconds: 1500,
    meters: 5000,
    steps: 4500,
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

  late _MockRouter router;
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
    router = _MockRouter();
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

    when(() => router.pushPath<Object?>(any())).thenAnswer((_) async => null);
    when(() => getWorkouts()).thenAnswer((_) async => Right([first, second]));
    when(() => observeWorkouts()).thenAnswer((_) => workoutsStream.stream);
    when(() => observeLive()).thenAnswer((_) => liveStream.stream);
    when(() => observeLive.current).thenReturn(null);
    when(
      () => startWorkout(params: any(named: 'params')),
    ).thenAnswer((_) async => Right(liveRun));
    when(
      () => readOption(option: WatchOption.profile),
    ).thenAnswer((_) async => const Right([170, 70, 25, 0]));
    when(() => readUnits()).thenAnswer((_) async => const Right(0));
  });

  tearDown(() async {
    await workoutsStream.close();
    await liveStream.close();
  });

  Future<void> pumpTab(WidgetTester tester) async {
    final locator = GetIt.asNewInstance()
      ..registerFactory<ExerciseBloc>(
        () => ExerciseBloc(
          getWorkouts: getWorkouts,
          observeWorkouts: observeWorkouts,
          observeLive: observeLive,
          startWorkout: startWorkout,
          updateWorkout: update,
          deleteWorkout: delete,
          readOption: readOption,
          readUnits: readUnits,
        ),
      );
    await tester.binding.setSurfaceSize(const Size(400, 1100));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      RepositoryProvider<GetIt>.value(
        value: locator,
        child: MaterialApp(
          theme: AppTheme.light,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
          home: Scaffold(
            body: StackRouterScope(
              controller: router,
              stateHash: 0,
              child: const ExerciseTabScreen(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('start card shows 4 sports and tapping walk updates CTA', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpTab(tester);

    expect(find.byKey(const Key('exercise_title')), findsOneWidget);
    expect(find.byKey(const Key('exercise_start_card')), findsOneWidget);
    expect(find.byKey(const Key('exercise_sport_run')), findsOneWidget);
    expect(find.byKey(const Key('exercise_sport_walk')), findsOneWidget);
    expect(find.byKey(const Key('exercise_sport_swim')), findsOneWidget);
    expect(find.byKey(const Key('exercise_sport_free')), findsOneWidget);
    expect(find.text('Start running'), findsOneWidget);
    expect(find.byKey(const Key('exercise_start_button')), findsOneWidget);

    await tester.tap(find.byKey(const Key('exercise_sport_walk')));
    await tester.pumpAndSettle();

    expect(find.text('Start walking'), findsOneWidget);
    expect(find.text('✓ Walking'), findsOneWidget);

    await tester.tap(find.byKey(const Key('exercise_start_button')));
    await tester.pumpAndSettle();

    verify(() => router.pushPath<Object?>(AppPaths.exerciseLive)).called(1);
    semantics.dispose();
  });

  testWidgets('exposes semantics identifiers for controls', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpTab(tester);

    for (final id in [
      'exercise_title',
      'exercise_start_card',
      'exercise_sport_run',
      'exercise_sport_walk',
      'exercise_sport_swim',
      'exercise_sport_free',
      'exercise_start_button',
      'exercise_total',
      'exercise_sort_newest',
      'exercise_sort_longest',
      'exercise_sort_farthest',
      'exercise_sort_calories',
      'exercise_workout_list',
      'exercise_workout_w1',
      'exercise_workout_w2',
    ]) {
      expect(find.byKey(Key(id)), findsOneWidget, reason: 'Missing Key($id)');
      expect(
        find.byWidgetPredicate(
          (widget) => widget is Semantics && widget.properties.identifier == id,
        ),
        findsOneWidget,
        reason: 'Missing Semantics(identifier: $id)',
      );
    }
    semantics.dispose();
  });

  testWidgets('banner replaces start card when live and opens live path', (
    tester,
  ) async {
    await pumpTab(tester);

    liveStream.add(liveRun);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('exercise_session_banner')), findsOneWidget);
    expect(find.byKey(const Key('exercise_start_card')), findsNothing);
    expect(find.text('In progress · Running'), findsOneWidget);
    expect(find.text('1:35 elapsed · Timer keeps running'), findsOneWidget);

    await tester.tap(find.byKey(const Key('exercise_session_open_button')));
    verify(() => router.pushPath<Object?>(AppPaths.exerciseLive)).called(1);
  });

  testWidgets('sort chips reorder rows and tapping row pushes workout path', (
    tester,
  ) async {
    await pumpTab(tester);

    Offset rowTop(String id) =>
        tester.getTopLeft(find.byKey(Key('exercise_workout_$id')));

    expect(rowTop('w2').dy, lessThan(rowTop('w1').dy));
    expect(find.byKey(const Key('exercise_total')), findsOneWidget);

    await tester.tap(find.byKey(const Key('exercise_sort_longest')));
    await tester.pumpAndSettle();

    expect(rowTop('w1').dy, lessThan(rowTop('w2').dy));

    await tester.tap(find.byKey(const Key('exercise_workout_w1')));
    verify(
      () => router.pushPath<Object?>(AppPaths.exerciseWorkoutPath('w1')),
    ).called(1);
  });

  testWidgets('shows empty state when there are no workouts', (tester) async {
    when(() => getWorkouts()).thenAnswer((_) async => const Right([]));
    await pumpTab(tester);

    expect(find.byKey(const Key('exercise_empty')), findsOneWidget);
    expect(find.text('No workouts yet'), findsOneWidget);
    expect(find.text('Saved workouts appear here.'), findsOneWidget);
    expect(find.byKey(const Key('exercise_total')), findsNothing);
  });

  testWidgets('shows failure state with retry button and recovers', (
    tester,
  ) async {
    var calls = 0;
    when(() => getWorkouts()).thenAnswer((_) async {
      calls++;
      if (calls == 1) {
        return const Left(
          Failure(messageKey: LocaleKeys.features_exercise_history_loadFailed),
        );
      }
      return Right([second]);
    });
    await pumpTab(tester);

    expect(find.byKey(const Key('exercise_retry_button')), findsOneWidget);
    await tester.tap(find.byKey(const Key('exercise_retry_button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('exercise_workout_w2')), findsOneWidget);
  });

  group('managing saved workouts from the list', () {
    Future<void> openMenu(WidgetTester tester, String id) async {
      await tester.tap(find.byKey(Key('exercise_workout_${id}_menu')));
      await tester.pumpAndSettle();
    }

    testWidgets('editing from the menu saves the new calories', (tester) async {
      when(
        () => update(workout: any(named: 'workout')),
      ).thenAnswer((_) async => Right(first));
      await pumpTab(tester);
      await openMenu(tester, 'w1');
      await tester.tap(find.byKey(const Key('exercise_workout_w1_edit')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('workout_edit_calories')),
        '222',
      );
      await tester.tap(find.byKey(const Key('workout_edit_save')));
      await tester.pumpAndSettle();

      final sent =
          verify(
                () => update(workout: captureAny(named: 'workout')),
              ).captured.single
              as Workout;
      expect([sent.id, sent.calories], ['w1', 222]);
      expect(find.text('Workout updated'), findsOneWidget);
    });

    testWidgets('deleting from the menu asks first and then removes it', (
      tester,
    ) async {
      when(() => delete(id: 'w2')).thenAnswer((_) async => const Right(null));
      await pumpTab(tester);
      await openMenu(tester, 'w2');
      await tester.tap(find.byKey(const Key('exercise_workout_w2_delete')));
      await tester.pumpAndSettle();

      expect(find.text('Delete this workout?'), findsOneWidget);
      verifyNever(() => delete(id: any(named: 'id')));
      await tester.tap(find.byKey(const Key('workout_delete_confirm')));
      await tester.pumpAndSettle();

      verify(() => delete(id: 'w2')).called(1);
      expect(find.text('Workout deleted'), findsOneWidget);
    });

    testWidgets('the list follows a deletion announced by the repository', (
      tester,
    ) async {
      await pumpTab(tester);
      workoutsStream.add([first]);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('exercise_workout_w2')), findsNothing);
      expect(find.byKey(const Key('exercise_workout_w1')), findsOneWidget);
    });

    testWidgets('cancelling the delete keeps the workout', (tester) async {
      await pumpTab(tester);
      await openMenu(tester, 'w2');
      await tester.tap(find.byKey(const Key('exercise_workout_w2_delete')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('workout_delete_cancel')));
      await tester.pumpAndSettle();

      verifyNever(() => delete(id: any(named: 'id')));
      expect(find.byKey(const Key('exercise_workout_w2')), findsOneWidget);
    });
  });
}
