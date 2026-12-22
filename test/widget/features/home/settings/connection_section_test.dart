import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/app/theme/app_theme.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/watch_link_state.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/watch_link_status.dart';
import 'package:ultima_companion/features/home/presentation/views/widgets/settings/sections/connection_section.dart';
import 'package:ultima_companion/features/watch_connection/domain/entities/remembered_watch.dart';
import 'package:ultima_companion/features/watch_connection/presentation/bloc/watch_connection_bloc.dart';

import '../../../helpers/test_app.dart';

class _MockBloc extends MockBloc<WatchConnectionEvent, WatchConnectionState>
    implements WatchConnectionBloc {}

void main() {
  setUpAll(() {
    loadTestTranslations();
    registerFallbackValue(const WatchDisconnectRequested());
  });

  const watch = RememberedWatch(id: 'a', name: 'E500', autoReconnect: true);

  Future<_MockBloc> pump(
    WidgetTester tester,
    WatchConnectionState state,
  ) async {
    final bloc = _MockBloc();
    when(() => bloc.state).thenReturn(state);
    await tester.pumpWidget(
      BlocProvider<WatchConnectionBloc>.value(
        value: bloc,
        child: MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(
            body: SingleChildScrollView(child: ConnectionSettingsSection()),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('settings_group_connection')));
    await tester.pumpAndSettle();
    return bloc;
  }

  OutlinedButton button(WidgetTester tester, String id) =>
      tester.widget(find.byKey(Key(id)));

  testWidgets('both buttons are disabled with no paired watch', (tester) async {
    await pump(tester, const WatchConnectionState());
    expect(button(tester, 'settings_connection_toggle').onPressed, isNull);
    expect(button(tester, 'settings_connection_forget').onPressed, isNull);
  });

  testWidgets('disconnects an active link', (tester) async {
    final bloc = await pump(
      tester,
      const WatchConnectionState(
        link: WatchLinkState(status: WatchLinkStatus.connected, deviceId: 'a'),
        remembered: watch,
      ),
    );
    expect(find.text('Disconnect'), findsOneWidget);
    await tester.tap(find.byKey(const Key('settings_connection_toggle')));
    verify(() => bloc.add(const WatchDisconnectRequested())).called(1);
  });

  testWidgets('reconnects when the link is down', (tester) async {
    final bloc = await pump(
      tester,
      const WatchConnectionState(remembered: watch),
    );
    await tester.tap(find.byKey(const Key('settings_connection_toggle')));
    verify(
      () => bloc.add(const WatchConnectRequested(id: 'a', name: 'E500')),
    ).called(1);
  });

  testWidgets('forget asks first, then forgets', (tester) async {
    final bloc = await pump(
      tester,
      const WatchConnectionState(remembered: watch),
    );
    await tester.tap(find.byKey(const Key('settings_connection_forget')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const Key('settings_connection_forget_cancel')),
    );
    await tester.pumpAndSettle();
    verifyNever(() => bloc.add(const WatchForgetRequested()));

    await tester.tap(find.byKey(const Key('settings_connection_forget')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const Key('settings_connection_forget_confirm')),
    );
    verify(() => bloc.add(const WatchForgetRequested())).called(1);
  });
}
