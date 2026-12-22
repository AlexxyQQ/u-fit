import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/app/router/app_router.dart';
import 'package:ultima_companion/config/constants/paths/app_path.dart';
import 'package:ultima_companion/core/services/navigation/presentation/navigation_service.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/watch_link_state.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/watch_session_state.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/watch_link_status.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/watch_option.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/watch_session_phase.dart';
import 'package:ultima_companion/features/app_settings/data/repositories/app_preferences_repository_impl.dart';
import 'package:ultima_companion/features/app_settings/domain/usecases/get_app_preferences_use_case.dart';
import 'package:ultima_companion/features/app_settings/domain/usecases/set_seed_color_use_case.dart';
import 'package:ultima_companion/features/app_settings/domain/usecases/set_sound_on_use_case.dart';
import 'package:ultima_companion/features/app_settings/presentation/bloc/theme_cubit.dart';
import 'package:ultima_companion/features/health/domain/entities/health_day.dart';
import 'package:ultima_companion/features/home/presentation/bloc/watch_dashboard_cubit.dart';
import 'package:ultima_companion/features/home/presentation/views/widgets/dashboard/dashboard_hero.dart';
import 'package:ultima_companion/features/home/presentation/views/widgets/dashboard/sonar_rings.dart';
import 'package:ultima_companion/features/watch_connection/domain/entities/remembered_watch.dart';
import 'package:ultima_companion/features/watch_connection/presentation/bloc/watch_connection_bloc.dart';

import '../../../helpers/in_memory_preferences_store.dart';
import '../../helpers/dashboard_harness.dart';
import '../../helpers/test_app.dart';

void main() {
  setUpAll(loadTestTranslations);

  const remembered = RememberedWatch(
    id: 'AA:BB',
    name: 'E500',
    autoReconnect: true,
  );
  const offline = WatchConnectionState(remembered: remembered);
  const ready = WatchConnectionState(
    link: WatchLinkState(status: WatchLinkStatus.connected, deviceId: 'AA:BB'),
    session: WatchSessionState(phase: WatchSessionPhase.ready, battery: 76),
    remembered: remembered,
  );

  Future<DashboardHarness> pump(
    WidgetTester tester, {
    required WatchConnectionState connection,
    List<HealthDay> saved = const [],
    List<WatchConnectionState> then = const [],
    void Function(DashboardHarness harness)? stub,
    bool still = true,
  }) async {
    final harness = DashboardHarness(connection: connection, saved: saved);
    stub?.call(harness);
    if (then.isNotEmpty) {
      whenListen(
        harness.watch,
        Stream.fromIterable(then),
        initialState: connection,
      );
    }
    final preferences = AppPreferencesRepositoryImpl(
      store: InMemoryPreferencesStore(),
    );
    final theme = ThemeCubit(
      getPreferences: GetAppPreferencesUseCase(repository: preferences),
      setSeedColor: SetSeedColorUseCase(repository: preferences),
      setSoundOn: SetSoundOnUseCase(repository: preferences),
    );
    addTearDown(theme.close);
    final router = AppRouter();
    await NavigationService(router: router).navigateToPath(path: AppPaths.home);
    await tester.pumpWidget(
      BlocProvider<ThemeCubit>.value(
        value: theme,
        child: harness.wrap(
          routerApp(
            router.config(),
            locator: harness.register(GetIt.asNewInstance()),
            still: still,
          ),
        ),
      ),
    );
    if (still) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump(const Duration(seconds: 1));
    }
    return harness;
  }

  String text(WidgetTester tester, String key) => [
    for (final widget in tester.widgetList<Text>(
      find.descendant(of: find.byKey(Key(key)), matching: find.byType(Text)),
    ))
      widget.data ?? '',
  ].join(' | ');

  testWidgets('offline shows what was last read and offers to reconnect', (
    tester,
  ) async {
    final today = DateTime.now();
    final harness = await pump(
      tester,
      connection: offline,
      saved: [
        HealthDay(
          date: DateTime(today.year, today.month, today.day),
          steps: 5432,
          calories: 210,
          distanceMeters: 3900,
          heartLow: 58,
          heartAverage: 71,
          heartHigh: 128,
          deepMinutes: 80,
          lightMinutes: 240,
          remMinutes: 60,
        ),
      ],
    );

    expect(find.text('E500'), findsOneWidget);
    expect(
      find.text(
        'Watch not connected. Keep Bluetooth on and your watch nearby, then '
        'try again. Reconnect to read current watch data.',
      ),
      findsOneWidget,
    );
    expect(text(tester, 'dashboard_tile_steps'), contains('5,432'));
    expect(text(tester, 'dashboard_tile_heart'), contains('71 bpm'));
    expect(text(tester, 'dashboard_tile_heart'), contains('58 to 128 bpm'));
    expect(text(tester, 'dashboard_tile_calories'), contains('210 kcal'));
    expect(text(tester, 'dashboard_tile_calories'), contains('3.9 km'));
    expect(text(tester, 'dashboard_tile_sleep'), contains('6 h 20 m'));
    expect(text(tester, 'dashboard_tile_sleep'), contains('Deep 1 h 20 m'));
    expect(text(tester, 'dashboard_battery'), contains('—'));
    verifyNever(() => harness.sync());

    await tester.tap(find.byKey(const Key('dashboard_reconnect_button')));
    verify(
      () => harness.watch.add(
        const WatchConnectRequested(id: 'AA:BB', name: 'E500'),
      ),
    ).called(1);
  });

  testWidgets('connecting reads the watch and shows its battery and goal', (
    tester,
  ) async {
    final today = DateTime.now();
    final harness = await pump(
      tester,
      connection: offline,
      then: [ready],
      stub: (harness) {
        when(() => harness.sync()).thenAnswer(
          (_) async => Right([
            HealthDay(
              date: DateTime(today.year, today.month, today.day),
              steps: 6000,
            ),
          ]),
        );
        when(() => harness.goal()).thenAnswer((_) async => const Right(8000));
        when(
          () => harness.option(option: WatchOption.dailyGoals),
        ).thenAnswer((_) async => const Right([8000, 450, 30]));
      },
    );

    verify(() => harness.sync()).called(1);
    expect(
      find.text(
        'Watch not connected. Keep Bluetooth on and your watch nearby, then '
        'try again. Reconnect to read current watch data.',
      ),
      findsNothing,
    );
    expect(text(tester, 'dashboard_battery'), contains('76%'));
    expect(text(tester, 'dashboard_tile_steps'), contains('6,000'));
    expect(text(tester, 'dashboard_tile_steps'), contains('75% of goal'));
    expect(text(tester, 'dashboard_tile_calories'), contains('Goal 450 kcal'));
    expect(
      tester.widget<Text>(find.byKey(const Key('dashboard_synced'))).data,
      'Last read just now',
    );

    final findWatch = find.byKey(const Key('dashboard_find_watch'));
    await tester.scrollUntilVisible(
      findWatch,
      80,
      scrollable: find.byType(Scrollable).first,
    );
    await Scrollable.ensureVisible(tester.element(findWatch), alignment: 0.5);
    await tester.pumpAndSettle();
    await tester.tap(findWatch);
    await tester.pumpAndSettle();

    verify(() => harness.find()).called(1);
    expect(find.text('Your watch is buzzing'), findsOneWidget);
  });

  testWidgets('the middle pill names the four connection states', (
    tester,
  ) async {
    const states = {
      'Connected': ready,
      'Connecting…': WatchConnectionState(
        link: WatchLinkState(status: WatchLinkStatus.connecting),
      ),
      'Disconnected': offline,
      'Not paired': WatchConnectionState(),
    };
    for (final MapEntry(key: word, value: connection) in states.entries) {
      await tester.pumpWidget(const SizedBox());
      await pump(tester, connection: connection, still: false);
      expect(text(tester, 'dashboard_connection'), '$word | Watch');
    }
  });

  testWidgets('the synced line says how fresh the reading is', (tester) async {
    final now = DateTime(2026, 12, 14, 10, 30);
    final read = DateTime(2026, 12, 14, 10, 25);
    final cases = [
      (const WatchDashboardState(syncing: true), true, 'Updating…'),
      (const WatchDashboardState(), false, 'No watch reading yet'),
      (WatchDashboardState(syncedAt: now), true, 'Last read just now'),
      (WatchDashboardState(syncedAt: read), true, 'Last read 5 min ago'),
      (WatchDashboardState(syncedAt: read), false, 'Last read 10:25'),
    ];
    for (final (state, connected, expected) in cases) {
      expect(
        state.syncedText(now: now, connected: connected, locale: 'en_US'),
        expected,
      );
    }
  });

  testWidgets('the glance bar fits a small phone with large text', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    for (final scale in [1.0, 2.0]) {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      await tester.pumpWidget(const SizedBox());
      await pump(tester, connection: offline);
      expect(tester.takeException(), isNull);
    }
    tester.platformDispatcher.clearTextScaleFactorTestValue();
  });

  testWidgets('the crown previews another time and comes back', (tester) async {
    await pump(tester, connection: offline);
    expect(
      find.text('Drag the crown up or down to preview another time'),
      findsOneWidget,
    );

    await tester.drag(
      find.byKey(const Key('dashboard_crown')),
      const Offset(0, -80),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Previewing'), findsOneWidget);

    await tester.tap(find.byKey(const Key('dashboard_back_to_now')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Previewing'), findsNothing);
  });

  testWidgets('the hero leans toward the touch and levels on release', (
    tester,
  ) async {
    await pump(tester, connection: offline, still: false);
    final hero = find.byType(DashboardHero);
    double lean() {
      final tilt = tester.widget<Transform>(
        find.descendant(of: hero, matching: find.byType(Transform)).first,
      );
      return tilt.transform.getRow(0).z;
    }

    final stage = tester.getTopLeft(hero) + const Offset(300, 130);
    final touch = await tester.startGesture(stage);
    await tester.pump(const Duration(milliseconds: 400));
    await touch.up();
    await tester.pump(const Duration(milliseconds: 400));
    expect(lean(), closeTo(0, 1e-6));
  });

  testWidgets('finding the watch sends sonar rings out of the hero', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 2400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pump(tester, connection: ready, still: false);
    final findWatch = find.byKey(const Key('dashboard_find_watch'));
    await tester.tap(findWatch);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      find.descendant(
        of: find.byType(SonarRings),
        matching: find.byType(Opacity),
      ),
      findsWidgets,
    );
  });
}
