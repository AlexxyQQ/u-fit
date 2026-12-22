import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/app/theme/app_theme.dart';
import 'package:ultima_companion/features/permission/domain/enums/app_permission.dart';
import 'package:ultima_companion/features/permission/domain/enums/app_permission_status.dart';
import 'package:ultima_companion/features/permission/presentation/bloc/permission_bloc.dart';
import 'package:ultima_companion/features/phone_events/domain/entities/forwarding_settings.dart';
import 'package:ultima_companion/features/phone_events/domain/entities/phone_event_entry.dart';
import 'package:ultima_companion/features/phone_events/domain/enums/delivery_status.dart';
import 'package:ultima_companion/features/phone_events/domain/enums/phone_event_kind.dart';
import 'package:ultima_companion/features/phone_events/presentation/bloc/phone_events_bloc.dart';
import 'package:ultima_companion/features/phone_events/presentation/views/screens/phone_events_screen.dart';
import 'package:ultima_companion/features/watch_connection/presentation/bloc/watch_connection_bloc.dart';

import '../../helpers/test_app.dart';

class _MockPhoneEventsBloc extends MockBloc<PhoneEventsEvent, PhoneEventsState>
    implements PhoneEventsBloc {}

class _MockPermissionBloc extends MockBloc<PermissionEvent, PermissionState>
    implements PermissionBloc {}

class _MockWatchBloc
    extends MockBloc<WatchConnectionEvent, WatchConnectionState>
    implements WatchConnectionBloc {}

void main() {
  setUpAll(loadTestTranslations);

  late _MockPhoneEventsBloc events;

  Future<void> pump(
    WidgetTester tester, {
    PhoneEventsState state = const PhoneEventsState(),
    PermissionState permissions = const PermissionState(),
  }) async {
    events = _MockPhoneEventsBloc();
    final permission = _MockPermissionBloc();
    final watch = _MockWatchBloc();
    whenListen(
      events,
      const Stream<PhoneEventsState>.empty(),
      initialState: state,
    );
    whenListen(
      permission,
      const Stream<PermissionState>.empty(),
      initialState: permissions,
    );
    whenListen(
      watch,
      const Stream<WatchConnectionState>.empty(),
      initialState: const WatchConnectionState(),
    );
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<PhoneEventsBloc>.value(value: events),
          BlocProvider<PermissionBloc>.value(value: permission),
          BlocProvider<WatchConnectionBloc>.value(value: watch),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          home: const PhoneEventsScreen(),
        ),
      ),
    );
  }

  testWidgets('toggles forwarding and stays usable with large text', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pump(
      tester,
      permissions: const PermissionState(
        statuses: {AppPermission.phone: AppPermissionStatus.granted},
      ),
    );

    final toggle = find.byKey(const Key('phone_events_forward_calls_switch'));
    await tester.scrollUntilVisible(
      toggle,
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(toggle);
    await tester.pumpAndSettle();
    await tester.tap(toggle);

    expect(tester.takeException(), isNull);
    verify(
      () => events.add(const PhoneEventsSettingsChanged(forwardCalls: false)),
    ).called(1);
  });

  testWidgets('shows the mockup sections with real data', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 2000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pump(
      tester,
      state: PhoneEventsState(
        settings: const ForwardingSettings(apps: {'com.whatsapp': 'WhatsApp'}),
        entries: [
          PhoneEventEntry(
            kind: PhoneEventKind.call,
            title: '',
            body: '',
            at: DateTime(2026, 1, 1, 8, 40),
            delivery: DeliveryStatus.forwarded,
          ),
        ],
      ),
    );

    expect(find.byKey(const Key('home_open_watch_button')), findsOneWidget);
    expect(find.text('Needs permission'), findsNWidgets(2));
    expect(find.text('WhatsApp'), findsOneWidget);
    expect(find.text('Location'), findsOneWidget);
    expect(find.text('Unknown caller'), findsOneWidget);
    expect(find.textContaining('Incoming call · '), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Forwarded')), findsOneWidget);

    await tester.tap(find.byKey(const Key('phone_events_app_com.whatsapp')));
    verifyNever(
      () => events.add(const PhoneEventsSettingsChanged(app: 'com.whatsapp')),
    );
  });

  testWidgets('collapses permissions to one row once all are allowed', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(400, 2000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pump(
      tester,
      state: const PhoneEventsState(hasNotificationAccess: true),
      permissions: PermissionState(
        statuses: {
          for (final permission in AppPermission.values)
            permission: AppPermissionStatus.granted,
        },
      ),
    );

    expect(find.text('All allowed'), findsOneWidget);
    expect(
      find.bySemanticsLabel(
        RegExp('All permissions allowed: Bluetooth, Location'),
      ),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('phone_events_grant_bluetooth_button')),
      findsNothing,
    );
  });

  testWidgets('lists each permission while one is missing', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 2000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pump(
      tester,
      permissions: const PermissionState(
        statuses: {AppPermission.bluetooth: AppPermissionStatus.granted},
      ),
    );

    expect(find.text('All allowed'), findsNothing);
    expect(find.bySemanticsLabel(RegExp('Allowed Bluetooth')), findsOneWidget);
    await tester.tap(
      find.byKey(const Key('phone_events_grant_notificationAccess_button')),
    );
    verify(() => events.add(const PhoneEventsAccessRequested())).called(1);
  });

  testWidgets('toggles an app tile while messages are forwarded', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 2000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pump(
      tester,
      state: const PhoneEventsState(
        hasNotificationAccess: true,
        settings: ForwardingSettings(apps: {'com.whatsapp': 'WhatsApp'}),
      ),
    );

    await tester.tap(find.byKey(const Key('phone_events_app_com.whatsapp')));
    verify(
      () => events.add(const PhoneEventsSettingsChanged(app: 'com.whatsapp')),
    ).called(1);
  });

  testWidgets('says nothing yet when there is no history', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 2000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pump(tester);

    expect(find.text('Nothing yet'), findsOneWidget);
    expect(
      find.bySemanticsLabel('No notifications or calls captured yet.'),
      findsOneWidget,
    );
  });

  testWidgets('lays out the whole page at large text', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 6000));
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pump(
      tester,
      state: PhoneEventsState(
        settings: const ForwardingSettings(
          apps: {'a': 'WhatsApp', 'b': 'Messenger', 'c': 'Gmail'},
        ),
        entries: [
          PhoneEventEntry(
            kind: PhoneEventKind.notification,
            appName: 'WhatsApp',
            title: 'A sender with a very long display name',
            body: '',
            at: DateTime(2026, 1, 1, 8, 40),
            delivery: DeliveryStatus.failed,
          ),
        ],
      ),
    );

    expect(find.text('Gmail'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
