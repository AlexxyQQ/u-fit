import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/app/theme/app_theme.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/watch_link_state.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/watch_session_state.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/watch_link_status.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/watch_session_phase.dart';
import 'package:ultima_companion/features/watch_connection/presentation/bloc/watch_connection_bloc.dart';
import 'package:ultima_companion/features/watch_settings/presentation/bloc/watch_controls_bloc.dart';

class MockControls extends MockBloc<WatchControlsEvent, WatchControlsState>
    implements WatchControlsBloc {}

class MockConnection
    extends MockBloc<WatchConnectionEvent, WatchConnectionState>
    implements WatchConnectionBloc {}

const readyConnection = WatchConnectionState(
  link: WatchLinkState(status: WatchLinkStatus.connected),
  session: WatchSessionState(phase: WatchSessionPhase.ready),
);

/// Pumps [section] with a mocked controls bloc; returns it for verification.
Future<MockControls> pumpSection(
  WidgetTester tester, {
  required Widget section,
  required WatchControlsState state,
  bool connected = true,
}) async {
  registerFallbackValue(const WatchControlsStarted());
  final controls = MockControls();
  when(() => controls.state).thenReturn(state);
  final connection = MockConnection();
  when(
    () => connection.state,
  ).thenReturn(connected ? readyConnection : const WatchConnectionState());
  final locator = GetIt.asNewInstance()
    ..registerFactory<WatchControlsBloc>(() => controls);
  await tester.pumpWidget(
    RepositoryProvider<GetIt>.value(
      value: locator,
      child: BlocProvider<WatchConnectionBloc>.value(
        value: connection,
        child: MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(body: SingleChildScrollView(child: section)),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return controls;
}
