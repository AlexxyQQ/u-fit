import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/app/theme/app_theme.dart';
import 'package:ultima_companion/features/about_you/presentation/bloc/about_you_cubit.dart';
import 'package:ultima_companion/features/app_settings/data/repositories/app_preferences_repository_impl.dart';
import 'package:ultima_companion/features/app_settings/domain/usecases/get_app_preferences_use_case.dart';
import 'package:ultima_companion/features/app_settings/domain/usecases/set_seed_color_use_case.dart';
import 'package:ultima_companion/features/app_settings/domain/usecases/set_sound_on_use_case.dart';
import 'package:ultima_companion/features/app_settings/presentation/bloc/theme_cubit.dart';
import 'package:ultima_companion/features/home/presentation/views/screens/settings_tab_screen.dart';
import 'package:ultima_companion/features/home/presentation/views/widgets/home/page_head.dart';
import 'package:ultima_companion/features/home/presentation/views/widgets/settings/settings_banner.dart';
import 'package:ultima_companion/features/home/presentation/views/widgets/settings/settings_card.dart';
import 'package:ultima_companion/features/home/presentation/views/widgets/settings/settings_select_row.dart';
import 'package:ultima_companion/features/watch_connection/presentation/bloc/watch_connection_bloc.dart';
import 'package:ultima_companion/features/watch_settings/presentation/bloc/watch_controls_bloc.dart';
import 'package:ultima_companion/features/watch_settings/presentation/bloc/watch_settings_bloc.dart';

import '../../../../helpers/in_memory_preferences_store.dart';
import '../../../helpers/connected_apps_stub.dart';
import '../../../helpers/drive_backup_stub.dart';
import '../../../helpers/test_app.dart';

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

  Future<void> setPhone(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(360, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpSettings(tester);
  }

  Finder group(String name) => find.byKey(Key('settings_group_$name'));

  testWidgets('page padding and group rhythm follow .dash-subview', (
    tester,
  ) async {
    await setPhone(tester);

    // .phone-scroll-body padding 8px 20px.
    expect(tester.getTopLeft(find.byKey(const Key('settings_title'))).dx, 20);
    expect(tester.getTopLeft(find.text('Changes save to your watch')).dy, 8);
    // .dash-subview gap 16 between head, banner and each group.
    final banner = tester.getRect(find.byType(SettingsBanner));
    expect(banner.left, 20);
    expect(banner.width, 320);
    final head = tester.getRect(find.byType(PageHead));
    expect(banner.top - head.bottom, 16);
    final screen = tester.getRect(group('screen'));
    expect(screen.top - banner.bottom, 16);
    // .set-group summary: min-height 56, full width.
    expect(screen.height, greaterThanOrEqualTo(56));
    expect(screen.width, 320);
    final alarms = tester.getRect(group('alarms'));
    expect(alarms.top - screen.bottom, 16);
  });

  testWidgets('open group: 8 under the summary, card 16/6, rows 52', (
    tester,
  ) async {
    await setPhone(tester);
    await tester.tap(group('screen'));
    await tester.pumpAndSettle();

    final summary = tester.getRect(group('screen'));
    final card = tester.getRect(find.byType(SettingsCard).first);
    expect(card.top - summary.bottom, 8);
    expect(card.left, 20);
    expect(card.width, 320);
    final row = tester.getRect(find.byType(SettingsSelectRow).first);
    expect(row.left - card.left, 16);
    expect(row.top - card.top, 6);
    expect(row.height, 52);
    expect(card.right - row.right, 16);
    final seg = tester.getRect(find.byKey(const Key('settings_time_format_0')));
    expect(seg.height, 32);
  });

  testWidgets('wide buttons are 40 high with 8 margin and a 48 tap target', (
    tester,
  ) async {
    await setPhone(tester);
    await tester.tap(group('alarms'));
    await tester.pumpAndSettle();

    final add = tester.getRect(find.byKey(const Key('settings_alarm_add')));
    expect(add.height, greaterThanOrEqualTo(48));
    expect(add.width, 288);
  });
}
