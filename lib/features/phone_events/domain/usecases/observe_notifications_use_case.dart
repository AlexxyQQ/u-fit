import 'package:injectable/injectable.dart';

import '../../../../core/services/phone_capture/domain/entities/captured_notification.dart';
import '../repositories/phone_events_repository.dart';

@lazySingleton
class ObserveNotificationsUseCase {
  const ObserveNotificationsUseCase({
    required IPhoneEventsRepository repository,
  }) : _repository = repository;

  final IPhoneEventsRepository _repository;

  Stream<CapturedNotification> call() => _repository.notifications;
}
