import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/app/theme/app_theme.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/watch_option.dart';
import 'package:ultima_companion/features/home/presentation/views/widgets/settings/sections/health_section.dart';
import 'package:ultima_companion/features/watch_settings/presentation/bloc/watch_controls_bloc.dart';

import '../../../helpers/test_app.dart';

class _Controls extends MockBloc<WatchControlsEvent, WatchControlsState>
    implements WatchControlsBloc {}

void main() {
  setUpAll(() {
    loadTestTranslations();
    registerFallbackValue(const WatchControlsRefreshed());
  });

  late _Controls controls;

  Future<void> pump(WidgetTester tester, WatchControlsState state) async {
    controls = _Controls();
    when(() => controls.state).thenReturn(state);
    final locator = GetIt.asNewInstance()
      ..registerFactory<WatchControlsBloc>(() => controls);
    await tester.pumpWidget(
      RepositoryProvider<GetIt>.value(
        value: locator,
        child: MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(
            body: SingleChildScrollView(child: HealthSettingsSection()),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('settings_group_health')));
    await tester.pumpAndSettle();
  }

  testWidgets('shows the mockup rows and toggles stress tracking', (
    tester,
  ) async {
    await pump(
      tester,
      const WatchControlsState(
        ready: true,
        options: {
          WatchOption.heartRateInterval: [6],
          WatchOption.stressMonitoring: [1],
        },
      ),
    );

    expect(find.text('Automatic heart rate'), findsOneWidget);
    expect(find.text('Every 30 minutes'), findsOneWidget);
    expect(find.textContaining('up to one interval'), findsOneWidget);
    expect(find.text('Above 140 bpm'), findsOneWidget);
    expect(find.text('Every 60 minutes, 09:00 to 18:00'), findsOneWidget);
    expect(find.text('8 cups a day'), findsOneWidget);

    await tester.tap(find.byKey(const Key('settings_stress')));
    verify(
      () => controls.add(
        const WatchControlsOptionChanged(
          option: WatchOption.stressMonitoring,
          values: [0],
        ),
      ),
    ).called(1);
  });

  testWidgets('does nothing while the watch is not connected', (tester) async {
    await pump(tester, const WatchControlsState());

    await tester.tap(find.byKey(const Key('settings_stress')));

    verifyNever(() => controls.add(any(that: isA<WatchControlsAction>())));
  });
}
