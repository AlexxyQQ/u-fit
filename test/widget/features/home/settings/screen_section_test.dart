import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/app/theme/app_theme.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/watch_option.dart';
import 'package:ultima_companion/features/home/presentation/views/widgets/settings/sections/screen_section.dart';
import 'package:ultima_companion/features/watch_settings/presentation/bloc/watch_controls_bloc.dart';
import 'package:ultima_companion/features/watch_settings/presentation/bloc/watch_settings_bloc.dart';

import '../../../helpers/test_app.dart';

class _Controls extends MockBloc<WatchControlsEvent, WatchControlsState>
    implements WatchControlsBloc {}

class _Settings extends MockBloc<WatchSettingsEvent, WatchSettingsState>
    implements WatchSettingsBloc {}

void main() {
  setUpAll(() {
    loadTestTranslations();
    registerFallbackValue(const WatchControlsRefreshed());
    registerFallbackValue(const WatchSettingsRefresh());
  });

  late _Controls controls;
  late _Settings settings;

  Future<void> pump(
    WidgetTester tester, {
    required WatchControlsState controlsState,
    required WatchSettingsState settingsState,
  }) async {
    controls = _Controls();
    settings = _Settings();
    when(() => controls.state).thenReturn(controlsState);
    when(() => settings.state).thenReturn(settingsState);
    final locator = GetIt.asNewInstance()
      ..registerFactory<WatchControlsBloc>(() => controls)
      ..registerFactory<WatchSettingsBloc>(() => settings);
    await tester.pumpWidget(
      RepositoryProvider<GetIt>.value(
        value: locator,
        child: MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(
            body: SingleChildScrollView(child: ScreenSettingsSection()),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('settings_group_screen')));
    await tester.pumpAndSettle();
  }

  testWidgets('shows the mockup rows and sends changes to the watch', (
    tester,
  ) async {
    await pump(
      tester,
      controlsState: const WatchControlsState(
        ready: true,
        options: {
          WatchOption.raiseToWake: [1],
          WatchOption.temperatureUnit: [0],
        },
      ),
      settingsState: const WatchSettingsState(
        ready: true,
        timeFormat: 1,
        units: 0,
        displayTime: 10,
        language: (current: 0, supported: {0, 1}),
      ),
    );

    expect(find.text('Time format'), findsOneWidget);
    expect(find.text('Watch language'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(find.text('10 seconds'), findsOneWidget);
    expect(find.text('07:00 to 22:00'), findsOneWidget);

    await tester.tap(find.text('12-hour'));
    verify(
      () => settings.add(const WatchSettingsTimeFormatChanged(0)),
    ).called(1);

    await tester.tap(find.byKey(const Key('settings_wake')));
    verify(
      () => controls.add(
        const WatchControlsOptionChanged(
          option: WatchOption.raiseToWake,
          values: [0],
        ),
      ),
    ).called(1);
  });

  testWidgets('does nothing while the watch is not connected', (tester) async {
    await pump(
      tester,
      controlsState: const WatchControlsState(),
      settingsState: const WatchSettingsState(),
    );

    await tester.tap(find.text('12-hour'));
    await tester.tap(find.byKey(const Key('settings_wake')));

    verifyNever(() => settings.add(any(that: isA<WatchSettingsAction>())));
    verifyNever(() => controls.add(any(that: isA<WatchControlsAction>())));
  });

  testWidgets('offers to retry the changes that did not reach the watch', (
    tester,
  ) async {
    await pump(
      tester,
      controlsState: const WatchControlsState(
        ready: true,
        failedKeys: {'o.raiseToWake'},
      ),
      settingsState: const WatchSettingsState(ready: true),
    );

    await tester.tap(find.byKey(const Key('watch_unsent_retry')));

    verify(() => controls.add(const WatchControlsRetried())).called(1);
  });
}
