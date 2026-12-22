import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/app/router/app_router.dart';
import 'package:ultima_companion/core/services/platform_capabilities/domain/platform_capabilities.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/watch_option.dart';
import 'package:ultima_companion/features/app_settings/domain/entities/app_preferences.dart';
import 'package:ultima_companion/features/app_settings/domain/usecases/get_app_preferences_use_case.dart';
import 'package:ultima_companion/features/app_settings/domain/usecases/set_has_onboarded_use_case.dart';
import 'package:ultima_companion/features/app_settings/presentation/bloc/theme_cubit.dart';
import 'package:ultima_companion/features/home/presentation/views/screens/home_screen.dart';
import 'package:ultima_companion/features/onboarding/domain/usecases/get_onboarding_steps_use_case.dart';
import 'package:ultima_companion/features/onboarding/presentation/bloc/onboarding_cubit.dart';
import 'package:ultima_companion/features/onboarding/presentation/views/screens/onboarding_screen.dart';
import 'package:ultima_companion/features/permission/domain/enums/app_permission.dart';
import 'package:ultima_companion/features/permission/domain/enums/app_permission_status.dart';
import 'package:ultima_companion/features/permission/presentation/bloc/permission_bloc.dart';
import 'package:ultima_companion/features/phone_events/presentation/bloc/phone_events_bloc.dart';
import 'package:ultima_companion/features/watch_connection/domain/entities/remembered_watch.dart';
import 'package:ultima_companion/features/watch_connection/presentation/bloc/watch_connection_bloc.dart';
import 'package:ultima_companion/features/watch_faces/domain/usecases/compile_custom_face_use_case.dart';
import 'package:ultima_companion/features/watch_faces/domain/usecases/install_custom_face_use_case.dart';
import 'package:ultima_companion/features/watch_settings/domain/usecases/read_step_goal_use_case.dart';
import 'package:ultima_companion/features/watch_settings/domain/usecases/read_watch_option_use_case.dart';
import 'package:ultima_companion/features/watch_settings/domain/usecases/set_step_goal_use_case.dart';
import 'package:ultima_companion/features/watch_settings/domain/usecases/set_watch_option_use_case.dart';
import 'package:ultima_companion/features/weather/presentation/bloc/weather_bloc.dart';

import '../../helpers/dashboard_harness.dart';
import '../../helpers/test_app.dart';

class _Capabilities extends Mock implements IPlatformCapabilities {}

class _Preferences extends Mock implements GetAppPreferencesUseCase {}

class _ReadOption extends Mock implements ReadWatchOptionUseCase {}

class _SetOption extends Mock implements SetWatchOptionUseCase {}

class _ReadGoal extends Mock implements ReadStepGoalUseCase {}

class _SetGoal extends Mock implements SetStepGoalUseCase {}

class _SetOnboarded extends Mock implements SetHasOnboardedUseCase {}

class _CompileFace extends Mock implements CompileCustomFaceUseCase {}

class _InstallFace extends Mock implements InstallCustomFaceUseCase {}

class _Watch extends MockBloc<WatchConnectionEvent, WatchConnectionState>
    implements WatchConnectionBloc {}

class _Events extends MockBloc<PhoneEventsEvent, PhoneEventsState>
    implements PhoneEventsBloc {}

class _Permissions extends MockBloc<PermissionEvent, PermissionState>
    implements PermissionBloc {}

class _Theme extends MockCubit<ThemeState> implements ThemeCubit {}

void main() {
  setUpAll(() {
    loadTestTranslations();
    registerFallbackValue(const PermissionChecked(AppPermission.bluetooth));
  });

  Future<_Permissions> pumpSetup(
    WidgetTester tester, {
    required _SetOnboarded setOnboarded,
    PermissionState granted = const PermissionState(),
    WatchConnectionState link = const WatchConnectionState(),
  }) async {
    final capabilities = _Capabilities();
    final preferences = _Preferences();
    final readOption = _ReadOption();
    final watch = _Watch();
    final events = _Events();
    final permissions = _Permissions();
    final theme = _Theme();
    when(() => capabilities.canForwardPhoneEvents).thenReturn(true);
    when(() => preferences()).thenReturn(const AppPreferences());
    when(
      () => readOption(option: WatchOption.profile),
    ).thenAnswer((_) async => const Right([170, 65, 30, 0]));
    when(
      () => setOnboarded(value: true),
    ).thenAnswer((_) async => const Right(null));
    when(() => watch.state).thenReturn(link);
    when(() => events.state).thenReturn(const PhoneEventsState());
    when(() => permissions.state).thenReturn(granted);
    when(() => theme.state).thenReturn(const ThemeState());
    when(
      () => theme.changeSeed(argb: any(named: 'argb')),
    ).thenAnswer((_) async {});
    final services = GetIt.asNewInstance()
      ..registerSingleton<GetAppPreferencesUseCase>(preferences)
      ..registerFactory<PermissionBloc>(() => permissions)
      ..registerFactory<OnboardingCubit>(
        () => OnboardingCubit(
          getSteps: GetOnboardingStepsUseCase(capabilities: capabilities),
          readOption: readOption,
          setOption: _SetOption(),
          readStepGoal: _ReadGoal(),
          setStepGoal: _SetGoal(),
          setHasOnboarded: setOnboarded,
          compileFace: _CompileFace(),
          installFace: _InstallFace(),
        ),
      );

    final harness = DashboardHarness()..register(services);
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<WeatherBloc>.value(value: harness.weather),
          BlocProvider<WatchConnectionBloc>.value(value: watch),
          BlocProvider<PhoneEventsBloc>.value(value: events),
          BlocProvider<ThemeCubit>.value(value: theme),
        ],
        child: routerApp(AppRouter().config(), locator: services),
      ),
    );
    await tester.pumpAndSettle();
    return permissions;
  }

  Future<void> tap(WidgetTester tester, String key) async {
    await tester.tap(find.byKey(Key(key)));
    await tester.pumpAndSettle();
  }

  testWidgets('skips the watch and finishes on home', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final setOnboarded = _SetOnboarded();
    await pumpSetup(tester, setOnboarded: setOnboarded);
    expect(find.text('Find your watch'), findsOneWidget);

    await tap(tester, 'onboarding_secondary_button');
    expect(find.text('Permissions'), findsOneWidget);
    for (var step = 0; step < 4; step++) {
      await tap(tester, 'onboarding_primary_button');
    }
    expect(find.text('Almost done'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('onboarding_review_face')));
    await tap(tester, 'onboarding_review_face');
    await tester.ensureVisible(find.byKey(const Key('onboarding_face_braun')));
    await tap(tester, 'onboarding_face_braun');
    await tap(tester, 'onboarding_colour_custom');
    await tap(tester, 'custom_colour_use');
    await tap(tester, 'onboarding_primary_button');
    expect(find.text('Braun Minimalist'), findsOneWidget);

    await tester.ensureVisible(
      find.byKey(const Key('onboarding_review_about')),
    );
    await tap(tester, 'onboarding_review_about');
    await tester.enterText(find.byKey(const Key('onboarding_age_field')), '12');
    await tester.pumpAndSettle();
    expect(find.textContaining('under 18'), findsOneWidget);
    await tap(tester, 'onboarding_primary_button');
    expect(find.text('Almost done'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Choose a watch face'), findsOneWidget);
  });

  testWidgets('finishing opens home', (tester) async {
    final setOnboarded = _SetOnboarded();
    await pumpSetup(tester, setOnboarded: setOnboarded);

    await tap(tester, 'onboarding_secondary_button');
    for (var step = 0; step < 5; step++) {
      await tap(tester, 'onboarding_primary_button');
    }

    expect(find.byKey(const Key('onboarding_done')), findsOneWidget);
    await tester.pump(OnboardingScreen.celebration);
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(HomeScreen), findsOneWidget);
    verify(() => setOnboarded(value: true)).called(1);
  });

  testWidgets('a permission tile asks once', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final permissions = await pumpSetup(
      tester,
      setOnboarded: _SetOnboarded(),
      granted: const PermissionState(
        statuses: {AppPermission.location: AppPermissionStatus.granted},
      ),
    );
    await tap(tester, 'onboarding_secondary_button');
    clearInteractions(permissions);

    expect(find.bySemanticsLabel('Location allowed'), findsOneWidget);
    await tap(tester, 'onboarding_permission_location');
    verifyNever(() => permissions.add(any()));

    await tap(tester, 'onboarding_permission_bluetooth');
    verify(() => permissions.add(any())).called(1);
  });

  testWidgets('a remembered watch that is away finishes as paired', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pumpSetup(
      tester,
      setOnboarded: _SetOnboarded(),
      link: const WatchConnectionState(
        remembered: RememberedWatch(
          id: 'a',
          name: 'Magnum',
          autoReconnect: true,
        ),
      ),
    );

    for (var step = 0; step < 5; step++) {
      await tap(
        tester,
        step == 0 ? 'onboarding_secondary_button' : 'onboarding_primary_button',
      );
    }
    await tap(tester, 'onboarding_primary_button');

    expect(find.text('Watch paired'), findsOneWidget);
    await tester.pump(OnboardingScreen.celebration);
    await tester.pump(const Duration(seconds: 1));
  });

  for (final size in const [Size(320, 568), Size(800, 360)]) {
    testWidgets('every step fits $size with large text', (tester) async {
      await tester.binding.setSurfaceSize(size);
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await pumpSetup(tester, setOnboarded: _SetOnboarded());

      await tap(tester, 'onboarding_secondary_button');
      for (var step = 0; step < 4; step++) {
        expect(tester.takeException(), isNull);
        await tap(tester, 'onboarding_primary_button');
      }

      expect(tester.takeException(), isNull);
    });
  }

  for (final (height, scale) in const [(653.0, 1.0), (640.0, 2.0)]) {
    testWidgets('real fonts fit 360x$height at text scale $scale', (
      tester,
    ) async {
      tester.view
        ..physicalSize = Size(360, height)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.runAsync(() async {
        for (final family in ['Inter', 'SpaceGrotesk']) {
          final bytes = File('assets/fonts/$family.ttf').readAsBytesSync();
          await (FontLoader(
            family,
          )..addFont(Future.value(bytes.buffer.asByteData()))).load();
        }
      });
      await pumpSetup(tester, setOnboarded: _SetOnboarded());

      void expectFits() {
        final scroll = tester.state<ScrollableState>(
          find
              .descendant(
                of: find.byType(CustomScrollView),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        final step = tester.widget<Text>(
          find.byKey(const Key('onboarding_headline')),
        );
        if (scale == 1) {
          expect(scroll.position.maxScrollExtent, 0, reason: step.data);
        }
        expect(tester.takeException(), isNull, reason: step.data);
      }

      expectFits();
      await tap(tester, 'onboarding_secondary_button');
      for (var step = 0; step < 4; step++) {
        expectFits();
        await tap(tester, 'onboarding_primary_button');
      }
      expectFits();
    });
  }
}
