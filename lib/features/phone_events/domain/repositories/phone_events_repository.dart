import '../../../../core/error/typedef.dart';
import '../../../../core/services/phone_capture/domain/entities/captured_notification.dart';
import '../../../../core/services/phone_capture/domain/entities/phone_call.dart';
import '../../../../core/services/watch_link/domain/entities/watch_protocol_event.dart';
import '../../../../core/services/watch_link/domain/enums/watch_media_key.dart';
import '../entities/forwarding_settings.dart';

abstract interface class IPhoneEventsRepository {
  Stream<CapturedNotification> get notifications;

  Stream<PhoneCall> get calls;

  Stream<WatchProtocolEvent> get watchEvents;

  bool get isWatchConnected;

  ForwardingSettings readSettings();

  ResultFuture<void> saveSettings({required ForwardingSettings settings});

  ResultFuture<void> sendNotification({
    required CapturedNotification notification,
    required String title,
    required String body,
  });

  ResultFuture<void> showIncomingCall({
    required String name,
    required String number,
  });

  ResultFuture<void> dismissWatchCall();

  ResultFuture<void> sendMissedCall({required String caller});

  ResultFuture<void> answerCallerName({required String number});

  ResultFuture<void> endPhoneCall();

  ResultFuture<void> pressMediaKey({required WatchMediaKey key});

  ResultFuture<bool> hasNotificationAccess();

  ResultFuture<void> openNotificationAccessSettings();
}
