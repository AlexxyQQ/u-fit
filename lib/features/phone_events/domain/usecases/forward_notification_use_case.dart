import 'package:injectable/injectable.dart';

import '../../../../core/services/phone_capture/domain/entities/captured_notification.dart';
import '../entities/phone_event_entry.dart';
import '../enums/delivery_status.dart';
import '../enums/phone_event_kind.dart';
import '../repositories/phone_events_repository.dart';

@lazySingleton
class ForwardNotificationUseCase {
  const ForwardNotificationUseCase({required IPhoneEventsRepository repository})
    : _repository = repository;

  final IPhoneEventsRepository _repository;

  Future<PhoneEventEntry> call({
    required CapturedNotification notification,
    required bool duringCall,
  }) async {
    final title = notification.title.isEmpty
        ? notification.appName
        : notification.title;
    var settings = _repository.readSettings();
    final package = notification.packageName;
    if (settings.apps[package] != notification.appName) {
      settings = settings.copyWith(
        apps: {...settings.apps, package: notification.appName},
      );
      await _repository.saveSettings(settings: settings);
    }
    var delivery = DeliveryStatus.skipped;
    if (!duringCall &&
        settings.forwardNotifications &&
        !settings.mutedApps.contains(package) &&
        _repository.isWatchConnected) {
      final result = await _repository.sendNotification(
        notification: notification,
        title: title,
        body: settings.hideMessageText ? '' : notification.text,
      );
      delivery = result.isRight()
          ? DeliveryStatus.forwarded
          : DeliveryStatus.failed;
    }
    return PhoneEventEntry(
      kind: PhoneEventKind.notification,
      title: title,
      body: notification.text,
      appName: notification.appName,
      at: notification.postedAt,
      delivery: delivery,
    );
  }
}
