import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/app/router/app_router.dart';
import 'package:ultima_companion/config/constants/paths/app_path.dart';
import 'package:ultima_companion/core/services/navigation/presentation/navigation_service.dart';
import 'package:ultima_companion/features/app_settings/data/repositories/app_preferences_repository_impl.dart';
import 'package:ultima_companion/features/app_settings/domain/entities/app_preferences.dart';
import 'package:ultima_companion/features/app_settings/domain/usecases/get_app_preferences_use_case.dart';
import 'package:ultima_companion/features/app_settings/domain/usecases/set_seed_color_use_case.dart';
import 'package:ultima_companion/features/app_settings/domain/usecases/set_sound_on_use_case.dart';
import 'package:ultima_companion/features/app_settings/presentation/bloc/theme_cubit.dart';
import 'package:ultima_companion/features/home/presentation/views/screens/home_screen.dart';
import 'package:ultima_companion/features/splash/presentation/views/screens/splash_screen.dart';

import '../../../helpers/in_memory_preferences_store.dart';
import '../../helpers/dashboard_harness.dart';
import '../../helpers/test_app.dart';

class _Preferences extends Mock implements GetAppPreferencesUseCase {}

void main() {
  setUpAll(loadTestTranslations);

  Widget themedApp(RouterConfig<Object> config, {GetIt? locator}) {
    final harness = DashboardHarness();
    final preferences = AppPreferencesRepositoryImpl(
      store: InMemoryPreferencesStore(),
    );
    return BlocProvider<ThemeCubit>(
      create: (_) => ThemeCubit(
        getPreferences: GetAppPreferencesUseCase(repository: preferences),
        setSeedColor: SetSeedColorUseCase(repository: preferences),
        setSoundOn: SetSoundOnUseCase(repository: preferences),
      ),
      child: harness.wrap(
        routerApp(
          config,
          locator: harness.register(locator ?? GetIt.asNewInstance()),
          still: true,
        ),
      ),
    );
  }

  GetIt onboarded() {
    final preferences = _Preferences();
    when(
      () => preferences(),
    ).thenReturn(const AppPreferences(hasOnboarded: true));
    return GetIt.asNewInstance()
      ..registerSingleton<GetAppPreferencesUseCase>(preferences);
  }

  testWidgets('splash replaces itself with home right after the first frame', (
    tester,
  ) async {
    final router = AppRouter();
    await tester.pumpWidget(themedApp(router.config(), locator: onboarded()));

    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byKey(const Key('home_title')), findsOneWidget);
    expect(find.byType(SplashScreen), findsNothing);
    expect(router.stack, hasLength(1));
    expect(router.current.name, HomeRoute.name);
  });

  testWidgets('home actions stay reachable with large text on a short screen', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 240));
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    final semantics = tester.ensureSemantics();
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(() => tester.binding.setSurfaceSize(null));

    try {
      await tester.pumpWidget(
        themedApp(AppRouter().config(), locator: onboarded()),
      );
      await tester.pumpAndSettle();

      final button = find.byKey(const Key('home_open_phone_events_button'));
      await tester.scrollUntilVisible(
        button,
        50,
        scrollable: find.byType(Scrollable).first,
      );
      await Scrollable.ensureVisible(tester.element(button), alignment: 0.5);
      await tester.pumpAndSettle();
      expect(button.hitTestable(), findsOneWidget);
      expect(tester.getSemantics(button).getSemanticsData().label, isNotEmpty);
      expect(tester.takeException(), isNull);
    } finally {
      semantics.dispose();
    }
  });

  testWidgets('a cold notification destination opens on the first frame', (
    tester,
  ) async {
    final router = AppRouter();
    final navigation = NavigationService(router: router);
    await navigation.navigateToPath(path: AppPaths.home);

    await tester.pumpWidget(themedApp(router.config()));
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(SplashScreen), findsNothing);
    expect(router.canPop(), isFalse);
  });
}
