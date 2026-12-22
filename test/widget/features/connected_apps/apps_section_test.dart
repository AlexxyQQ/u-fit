import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/app/theme/app_theme.dart';
import 'package:ultima_companion/features/connected_apps/domain/entities/connected_app_status.dart';
import 'package:ultima_companion/features/connected_apps/domain/entities/connected_apps_overview.dart';
import 'package:ultima_companion/features/connected_apps/domain/enums/connected_app_kind.dart';
import 'package:ultima_companion/features/connected_apps/domain/enums/connected_app_state.dart';
import 'package:ultima_companion/features/connected_apps/presentation/bloc/connected_apps_cubit.dart';
import 'package:ultima_companion/features/home/presentation/views/widgets/settings/sections/apps_section.dart';

import '../../helpers/test_app.dart';

class _MockConnectedAppsCubit extends MockCubit<ConnectedAppsState>
    implements ConnectedAppsCubit {}

void main() {
  setUpAll(() {
    loadTestTranslations();
    registerFallbackValue(ConnectedAppKind.healthConnect);
  });

  testWidgets(
    'renders connected, available, unavailable apps and triggers actions',
    (tester) async {
      final cubit = _MockConnectedAppsCubit();
      final state = ConnectedAppsState(
        overview: ConnectedAppsOverview(
          strava: ConnectedAppStatus(
            kind: ConnectedAppKind.strava,
            state: ConnectedAppState.connected,
            accountLabel: 'Alex',
            lastSyncedAt: DateTime(2026, 12, 22, 9, 15),
          ),
          appleHealth: const ConnectedAppStatus(
            kind: ConnectedAppKind.appleHealth,
            state: ConnectedAppState.unavailable,
          ),
          healthConnect: const ConnectedAppStatus(
            kind: ConnectedAppKind.healthConnect,
          ),
        ),
      );
      whenListen(
        cubit,
        Stream<ConnectedAppsState>.value(state),
        initialState: state,
      );
      when(
        () => cubit.sync(kind: ConnectedAppKind.strava),
      ).thenAnswer((_) async {});
      when(
        () => cubit.connect(kind: ConnectedAppKind.healthConnect),
      ).thenAnswer((_) async {});
      when(() => cubit.exportCsv()).thenAnswer((_) async {});

      final locator = GetIt.asNewInstance()
        ..registerFactory<ConnectedAppsCubit>(() => cubit);

      await tester.pumpWidget(
        RepositoryProvider<GetIt>.value(
          value: locator,
          child: MaterialApp(
            theme: AppTheme.light,
            home: const Scaffold(
              body: SingleChildScrollView(child: AppsSettingsSection()),
            ),
          ),
        ),
      );
      await tester.tap(find.byKey(const Key('settings_group_apps')));
      await tester.pumpAndSettle();

      final appleButton = tester.widget<OutlinedButton>(
        find.byKey(const Key('settings_apps_apple')),
      );
      expect(appleButton.onPressed, isNull);

      await tester.tap(find.byKey(const Key('settings_apps_strava_sync')));
      await tester.pump();
      verify(() => cubit.sync(kind: ConnectedAppKind.strava)).called(1);

      await tester.tap(find.byKey(const Key('settings_apps_google')));
      await tester.pump();
      verify(
        () => cubit.connect(kind: ConnectedAppKind.healthConnect),
      ).called(1);

      await tester.tap(find.byKey(const Key('settings_apps_export')));
      await tester.pump();
      verify(() => cubit.exportCsv()).called(1);
    },
  );
}
