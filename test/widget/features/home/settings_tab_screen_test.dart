import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/app/theme/app_theme.dart';
import 'package:ultima_companion/core/presentation/design/enums/seed_preset.dart';
import 'package:ultima_companion/features/about_you/presentation/bloc/about_you_cubit.dart';
import 'package:ultima_companion/features/app_settings/data/repositories/app_preferences_repository_impl.dart';
import 'package:ultima_companion/features/app_settings/domain/usecases/get_app_preferences_use_case.dart';
import 'package:ultima_companion/features/app_settings/domain/usecases/set_seed_color_use_case.dart';
import 'package:ultima_companion/features/app_settings/domain/usecases/set_sound_on_use_case.dart';
import 'package:ultima_companion/features/app_settings/presentation/bloc/theme_cubit.dart';
import 'package:ultima_companion/features/home/presentation/enums/dashboard_link.dart';
import 'package:ultima_companion/features/home/presentation/views/screens/settings_tab_screen.dart';
import 'package:ultima_companion/features/watch_connection/presentation/bloc/watch_connection_bloc.dart';
import 'package:ultima_companion/features/watch_settings/presentation/bloc/watch_controls_bloc.dart';
import 'package:ultima_companion/features/watch_settings/presentation/bloc/watch_settings_bloc.dart';

import '../../../helpers/in_memory_preferences_store.dart';
import '../../helpers/connected_apps_stub.dart';
import '../../helpers/drive_backup_stub.dart';
import '../../helpers/test_app.dart';

class _Controls extends MockBloc<WatchControlsEvent, WatchControlsState>
    implements WatchControlsBloc {}

class _Settings extends MockBloc<WatchSettingsEvent, WatchSettingsState>
    implements WatchSettingsBloc {}

class _About extends MockCubit<AboutYouState> implements AboutYouCubit {}

class _Connection extends MockBloc<WatchConnectionEvent, WatchConnectionState>
    implements WatchConnectionBloc {}

void main() {
  setUpAll(() {
    loadTestTranslations();
    registerFallbackValue(const WatchControlsRefreshed());
    registerFallbackValue(const WatchSettingsRefresh());
  });

  late ThemeCubit theme;

  Future<void> pumpSettings(WidgetTester tester) async {
    final preferences = AppPreferencesRepositoryImpl(
      store: InMemoryPreferencesStore(),
    );
    theme = ThemeCubit(
      getPreferences: GetAppPreferencesUseCase(repository: preferences),
      setSeedColor: SetSeedColorUseCase(repository: preferences),
      setSoundOn: SetSoundOnUseCase(repository: preferences),
    );
    addTearDown(theme.close);
    final controls = _Controls();
    when(() => controls.state).thenReturn(const WatchControlsState());
    final settings = _Settings();
    when(() => settings.state).thenReturn(const WatchSettingsState());
    final about = _About();
    when(() => about.state).thenReturn(AboutYouState(today: DateTime(2026)));
    final connection = _Connection();
    when(() => connection.state).thenReturn(const WatchConnectionState());
    final locator = GetIt.asNewInstance()
      ..registerFactory<WatchControlsBloc>(() => controls)
      ..registerFactory<WatchSettingsBloc>(() => settings)
      ..registerFactory<AboutYouCubit>(() => about);
    DriveBackupCubitStub.register(locator);
    ConnectedAppsCubitStub.register(locator);
    await tester.pumpWidget(
      RepositoryProvider<GetIt>.value(
        value: locator,
        child: MultiBlocProvider(
          providers: [
            BlocProvider<ThemeCubit>.value(value: theme),
            BlocProvider<WatchConnectionBloc>.value(value: connection),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: const Scaffold(body: SettingsTabScreen()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> open(WidgetTester tester, String group) async {
    final finder = find.byKey(Key('settings_group_$group'));
    await tester.scrollUntilVisible(finder, 100);
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('shows every settings group from the mockup in order', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(400, 4000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pumpSettings(tester);

    expect(find.byKey(const Key('settings_title')), findsOneWidget);
    final tops = [
      for (final group in [
        'screen',
        'alarms',
        'health',
        'goals',
        'contacts',
        'apps',
        'backup',
        'you',
        'developer',
        'connection',
      ])
        tester.getTopLeft(find.byKey(Key('settings_group_$group'))).dy,
    ];
    expect(tops, orderedEquals([...tops]..sort()));
    expect(tops.toSet(), hasLength(10));
  });

  testWidgets('says the watch is needed while it is away', (tester) async {
    await pumpSettings(tester);
    expect(find.text('Connect it to change its settings.'), findsOneWidget);
  });

  testWidgets('the screen group holds its controls inline', (tester) async {
    await pumpSettings(tester);
    expect(find.byKey(const Key('settings_time_format_0')), findsNothing);

    await open(tester, 'screen');

    expect(find.byKey(const Key('settings_time_format_0')), findsOneWidget);
  });

  testWidgets('about you is a row and watch test sits in developer', (
    tester,
  ) async {
    await pumpSettings(tester);
    await open(tester, 'you');
    expect(find.byKey(const Key('settings_open_about')), findsOneWidget);
    expect(find.byKey(Key(DashboardLink.watchTest.identifier)), findsNothing);

    await open(tester, 'developer');

    expect(find.byKey(Key(DashboardLink.watchTest.identifier)), findsOneWidget);
  });

  testWidgets('picking a colour changes the app colour', (tester) async {
    await pumpSettings(tester);
    await open(tester, 'you');
    final blue = find.byKey(const Key('settings_colour_blue'));
    await tester.ensureVisible(blue);
    await tester.pumpAndSettle();

    await tester.tap(blue);
    await tester.pump();

    expect(theme.state.seed, SeedPreset.blue.argb);
  });
}
