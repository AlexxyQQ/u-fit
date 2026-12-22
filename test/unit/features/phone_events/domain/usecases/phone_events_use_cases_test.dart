import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/core/error/failure.dart';
import 'package:ultima_companion/core/services/phone_capture/domain/entities/captured_notification.dart';
import 'package:ultima_companion/core/services/phone_capture/domain/entities/phone_call.dart';
import 'package:ultima_companion/core/services/phone_capture/domain/enums/call_state.dart';
import 'package:ultima_companion/features/phone_events/domain/entities/forwarding_settings.dart';
import 'package:ultima_companion/features/phone_events/domain/enums/delivery_status.dart';
import 'package:ultima_companion/features/phone_events/domain/enums/phone_event_kind.dart';
import 'package:ultima_companion/features/phone_events/domain/repositories/phone_events_repository.dart';
import 'package:ultima_companion/features/phone_events/domain/usecases/forward_incoming_call_use_case.dart';
import 'package:ultima_companion/features/phone_events/domain/usecases/forward_missed_call_use_case.dart';
import 'package:ultima_companion/features/phone_events/domain/usecases/forward_notification_use_case.dart';

class _MockRepository extends Mock implements IPhoneEventsRepository {}

void main() {
  late _MockRepository repository;

  final notification = CapturedNotification(
    packageName: 'com.whatsapp',
    appName: 'WhatsApp',
    title: '',
    text: 'Hi',
    postedAt: DateTime(2026),
  );
  final call = PhoneCall(
    state: CallState.ringing,
    at: DateTime(2026),
    number: '123',
  );

  setUpAll(() {
    registerFallbackValue(notification);
    registerFallbackValue(const ForwardingSettings());
  });

  setUp(() {
    repository = _MockRepository();
    when(
      () => repository.readSettings(),
    ).thenReturn(const ForwardingSettings());
    when(() => repository.isWatchConnected).thenReturn(true);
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
  });

  group('ForwardNotificationUseCase', () {
    test('sends the notification and uses the app name as a title', () async {
      final entry = await ForwardNotificationUseCase(repository: repository)(
        notification: notification,
        duringCall: false,
      );

      expect(entry.delivery, DeliveryStatus.forwarded);
      verify(
        () => repository.sendNotification(
          notification: notification,
          title: 'WhatsApp',
          body: 'Hi',
        ),
      ).called(1);
    });

    for (final (name, settings, connected) in [
      (
        'the toggle is off',
        const ForwardingSettings(forwardNotifications: false),
        true,
      ),
      ('no watch is connected', const ForwardingSettings(), false),
      (
        'the app is switched off',
        const ForwardingSettings(mutedApps: {'com.whatsapp'}),
        true,
      ),
    ]) {
      test('skips when $name', () async {
        when(() => repository.readSettings()).thenReturn(settings);
        when(() => repository.isWatchConnected).thenReturn(connected);

        final entry = await ForwardNotificationUseCase(repository: repository)(
          notification: notification,
          duringCall: false,
        );

        expect(entry.delivery, DeliveryStatus.skipped);
        verifyNever(
          () => repository.sendNotification(
            notification: any(named: 'notification'),
            title: any(named: 'title'),
            body: any(named: 'body'),
          ),
        );
      });
    }

    test('learns the app and keeps the text off the watch', () async {
      when(
        () => repository.readSettings(),
      ).thenReturn(const ForwardingSettings(hideMessageText: true));

      await ForwardNotificationUseCase(repository: repository)(
        notification: notification,
        duringCall: false,
      );

      verify(
        () => repository.saveSettings(
          settings: const ForwardingSettings(
            hideMessageText: true,
            apps: {'com.whatsapp': 'WhatsApp'},
          ),
        ),
      ).called(1);
      verify(
        () => repository.sendNotification(
          notification: notification,
          title: 'WhatsApp',
          body: '',
        ),
      ).called(1);
    });

    test('holds a notification back during a call', () async {
      final entry = await ForwardNotificationUseCase(repository: repository)(
        notification: notification,
        duringCall: true,
      );

      expect(entry.delivery, DeliveryStatus.skipped);
    });

    test('marks a failed send', () async {
      when(
        () => repository.sendNotification(
          notification: any(named: 'notification'),
          title: any(named: 'title'),
          body: any(named: 'body'),
        ),
      ).thenAnswer((_) async => const Left(Failure.unknown()));

      final entry = await ForwardNotificationUseCase(repository: repository)(
        notification: notification,
        duringCall: false,
      );

      expect(entry.delivery, DeliveryStatus.failed);
    });
  });

  group('ForwardMissedCallUseCase', () {
    setUp(
      () => when(
        () => repository.sendMissedCall(caller: any(named: 'caller')),
      ).thenAnswer((_) async => const Right(null)),
    );

    test('sends the number when there is no contact name', () async {
      final entry = await ForwardMissedCallUseCase(repository: repository)(
        missed: call,
      );

      expect(entry.kind, PhoneEventKind.missedCall);
      expect(entry.delivery, DeliveryStatus.forwarded);
      verify(() => repository.sendMissedCall(caller: '123')).called(1);
    });

    test('skips an unknown caller', () async {
      final entry = await ForwardMissedCallUseCase(repository: repository)(
        missed: PhoneCall(state: CallState.idle, at: DateTime(2026)),
      );

      expect(entry.delivery, DeliveryStatus.skipped);
    });
  });

  group('ForwardIncomingCallUseCase', () {
    test('uses the number when there is no contact name', () async {
      final entry = await ForwardIncomingCallUseCase(repository: repository)(
        incoming: call,
      );

      expect(entry.delivery, DeliveryStatus.forwarded);
      verify(
        () => repository.showIncomingCall(name: '123', number: '123'),
      ).called(1);
    });

    test('skips when call forwarding is off', () async {
      when(
        () => repository.readSettings(),
      ).thenReturn(const ForwardingSettings(forwardCalls: false));

      final entry = await ForwardIncomingCallUseCase(repository: repository)(
        incoming: call,
      );

      expect(entry.delivery, DeliveryStatus.skipped);
    });
  });
}
