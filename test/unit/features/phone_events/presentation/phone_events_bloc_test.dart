import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/core/services/phone_capture/domain/entities/captured_notification.dart';
import 'package:ultima_companion/core/services/phone_capture/domain/entities/phone_call.dart';
import 'package:ultima_companion/core/services/phone_capture/domain/enums/call_state.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/watch_protocol_event.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/watch_media_key.dart';
import 'package:ultima_companion/features/phone_events/domain/entities/forwarding_settings.dart';
import 'package:ultima_companion/features/phone_events/domain/enums/delivery_status.dart';
import 'package:ultima_companion/features/phone_events/domain/enums/phone_event_kind.dart';
import 'package:ultima_companion/features/phone_events/domain/repositories/phone_events_repository.dart';
import 'package:ultima_companion/features/phone_events/domain/usecases/answer_caller_name_use_case.dart';
import 'package:ultima_companion/features/phone_events/domain/usecases/dismiss_watch_call_use_case.dart';
import 'package:ultima_companion/features/phone_events/domain/usecases/forward_incoming_call_use_case.dart';
import 'package:ultima_companion/features/phone_events/domain/usecases/forward_missed_call_use_case.dart';
import 'package:ultima_companion/features/phone_events/domain/usecases/forward_notification_use_case.dart';
import 'package:ultima_companion/features/phone_events/domain/usecases/get_forwarding_settings_use_case.dart';
import 'package:ultima_companion/features/phone_events/domain/usecases/has_notification_access_use_case.dart';
import 'package:ultima_companion/features/phone_events/domain/usecases/observe_notifications_use_case.dart';
import 'package:ultima_companion/features/phone_events/domain/usecases/observe_phone_calls_use_case.dart';
import 'package:ultima_companion/features/phone_events/domain/usecases/observe_watch_events_use_case.dart';
import 'package:ultima_companion/features/phone_events/domain/usecases/open_notification_access_use_case.dart';
import 'package:ultima_companion/features/phone_events/domain/usecases/press_media_key_use_case.dart';
import 'package:ultima_companion/features/phone_events/domain/usecases/reject_call_from_watch_use_case.dart';
import 'package:ultima_companion/features/phone_events/domain/usecases/set_forwarding_settings_use_case.dart';
import 'package:ultima_companion/features/phone_events/presentation/bloc/phone_events_bloc.dart';

class _MockRepository extends Mock implements IPhoneEventsRepository {}

void main() {
  late _MockRepository repository;
  late StreamController<CapturedNotification> notifications;
  late StreamController<PhoneCall> calls;
  late StreamController<WatchProtocolEvent> watchEvents;
  late PhoneEventsBloc bloc;

  final at = DateTime(2026);

  CapturedNotification notification({String text = 'Hi', int seconds = 0}) =>
      CapturedNotification(
        packageName: 'com.whatsapp',
        appName: 'WhatsApp',
        title: 'Sam',
        text: text,
        postedAt: at.add(Duration(seconds: seconds)),
      );

  PhoneCall call(CallState state, {String? number}) =>
      PhoneCall(state: state, at: at, number: number);

  setUpAll(() {
    registerFallbackValue(
      CapturedNotification(
        packageName: 'p',
        appName: 'a',
        title: 't',
        text: 'b',
        postedAt: at,
      ),
    );
    registerFallbackValue(const ForwardingSettings());
  });

  setUp(() async {
    repository = _MockRepository();
    notifications = StreamController.broadcast();
    calls = StreamController.broadcast();
    watchEvents = StreamController.broadcast();
    when(
      () => repository.notifications,
    ).thenAnswer((_) => notifications.stream);
    when(() => repository.calls).thenAnswer((_) => calls.stream);
    when(() => repository.watchEvents).thenAnswer((_) => watchEvents.stream);
    when(() => repository.isWatchConnected).thenReturn(true);
    when(
      () => repository.readSettings(),
    ).thenReturn(const ForwardingSettings());
    when(
      repository.hasNotificationAccess,
    ).thenAnswer((_) async => const Right(true));
    when(
      () => repository.saveSettings(settings: any(named: 'settings')),
    ).thenAnswer((_) async => const Right(null));
    when(
      () => repository.sendNotification(
        notification: any(named: 'notification'),
        title: any(named: 'title'),
        body: any(named: 'body'),
      ),
    ).thenAnswer((_) async => const Right(null));
    when(
      () => repository.showIncomingCall(
        name: any(named: 'name'),
        number: any(named: 'number'),
      ),
    ).thenAnswer((_) async => const Right(null));
    when(
      repository.dismissWatchCall,
    ).thenAnswer((_) async => const Right(null));
    when(repository.endPhoneCall).thenAnswer((_) async => const Right(null));
    when(
      () => repository.sendMissedCall(caller: any(named: 'caller')),
    ).thenAnswer((_) async => const Right(null));
    when(
      () => repository.answerCallerName(number: any(named: 'number')),
    ).thenAnswer((_) async => const Right(null));

    bloc = PhoneEventsBloc(
      observeNotifications: ObserveNotificationsUseCase(repository: repository),
      observeCalls: ObservePhoneCallsUseCase(repository: repository),
      observeWatchEvents: ObserveWatchEventsUseCase(repository: repository),
      forwardNotification: ForwardNotificationUseCase(repository: repository),
      forwardCall: ForwardIncomingCallUseCase(repository: repository),
      forwardMissedCall: ForwardMissedCallUseCase(repository: repository),
      answerCallerName: AnswerCallerNameUseCase(repository: repository),
      dismissWatchCall: DismissWatchCallUseCase(repository: repository),
      rejectCall: RejectCallFromWatchUseCase(repository: repository),
      getSettings: GetForwardingSettingsUseCase(repository: repository),
      setSettings: SetForwardingSettingsUseCase(repository: repository),
      hasAccess: HasNotificationAccessUseCase(repository: repository),
      openAccess: OpenNotificationAccessUseCase(repository: repository),
      pressMediaKey: PressMediaKeyUseCase(repository: repository),
    )..add(const PhoneEventsStarted());
    await pumpEventQueue();
  });

  tearDown(() async {
    await bloc.close();
    await notifications.close();
    await calls.close();
    await watchEvents.close();
  });

  test('presses the matching key for a music button on the watch', () async {
    when(
      () => repository.pressMediaKey(key: WatchMediaKey.next),
    ).thenAnswer((_) async => const Right(null));

    watchEvents.add(const WatchMediaKeyPressed(WatchMediaKey.next));
    await pumpEventQueue();

    verify(() => repository.pressMediaKey(key: WatchMediaKey.next)).called(1);
  });

  Future<void> emitCall(PhoneCall value) async {
    calls.add(value);
    await pumpEventQueue();
  }

  test('start loads settings and access', () {
    expect(bloc.state.hasNotificationAccess, isTrue);
    expect(bloc.state.settings, const ForwardingSettings());
  });

  test('an unanswered call is reported as missed', () async {
    await emitCall(call(CallState.ringing, number: '123'));
    await emitCall(call(CallState.idle));

    verify(() => repository.sendMissedCall(caller: '123')).called(1);
    expect(bloc.state.entries.first.kind, PhoneEventKind.missedCall);
  });

  test('an answered call is not missed', () async {
    await emitCall(call(CallState.ringing, number: '123'));
    await emitCall(call(CallState.offHook));
    await emitCall(call(CallState.idle));

    verifyNever(() => repository.sendMissedCall(caller: any(named: 'caller')));
  });

  test('a call rejected on the watch is not missed', () async {
    await emitCall(call(CallState.ringing, number: '123'));
    watchEvents.add(const WatchRejectCallRequested());
    await pumpEventQueue();
    await emitCall(call(CallState.idle));

    verifyNever(() => repository.sendMissedCall(caller: any(named: 'caller')));
  });

  test('holds notifications back while in a call', () async {
    await emitCall(call(CallState.offHook));
    notifications.add(notification());
    await pumpEventQueue();

    expect(bloc.state.entries.single.delivery, DeliveryStatus.skipped);
  });

  test('answers a caller name request from the watch', () async {
    watchEvents.add(const WatchCallerNameRequested('123'));
    await pumpEventQueue();

    verify(() => repository.answerCallerName(number: '123')).called(1);
  });

  test('records and forwards a captured notification', () async {
    notifications.add(notification());
    await pumpEventQueue();

    expect(bloc.state.entries.single.delivery, DeliveryStatus.forwarded);
  });

  test('ignores a quick repeat but keeps a new message', () async {
    notifications
      ..add(notification())
      ..add(notification(seconds: 1))
      ..add(notification(text: 'Bye', seconds: 2));
    await pumpEventQueue();

    expect(bloc.state.entries.map((e) => e.body), ['Bye', 'Hi']);
  });

  test('dismisses the watch call when the phone stops ringing', () async {
    await emitCall(call(CallState.ringing, number: '123'));
    expect(bloc.state.watchShowsCall, isTrue);

    await emitCall(call(CallState.idle));

    expect(bloc.state.watchShowsCall, isFalse);
    expect(bloc.state.ringing, isNull);
    verify(repository.dismissWatchCall).called(1);
  });

  test('a late number replaces the numberless call entry', () async {
    await emitCall(call(CallState.ringing));
    await emitCall(call(CallState.ringing, number: '123'));
    await emitCall(call(CallState.ringing));

    expect(bloc.state.entries.single.body, '123');
  });

  test('a watch rejection ends a ringing call', () async {
    await emitCall(call(CallState.ringing, number: '123'));

    watchEvents.add(const WatchRejectCallRequested());
    await pumpEventQueue();

    verify(repository.endPhoneCall).called(1);
  });

  test('a watch rejection is ignored when nothing is ringing', () async {
    watchEvents.add(const WatchRejectCallRequested());
    await pumpEventQueue();

    verifyNever(repository.endPhoneCall);
  });

  test('persists a toggle without touching the other one', () async {
    bloc.add(const PhoneEventsSettingsChanged(forwardCalls: false));
    await pumpEventQueue();

    expect(bloc.state.settings, const ForwardingSettings(forwardCalls: false));
  });

  test('clears the history', () async {
    notifications.add(notification());
    await pumpEventQueue();

    bloc.add(const PhoneEventsHistoryCleared());
    await pumpEventQueue();

    expect(bloc.state.entries, isEmpty);
  });
}
