import 'entities/captured_notification.dart';

abstract interface class INotificationCapture {
  Stream<CapturedNotification> get notifications;

  Future<bool> hasAccess();

  Future<void> openAccessSettings();
}
