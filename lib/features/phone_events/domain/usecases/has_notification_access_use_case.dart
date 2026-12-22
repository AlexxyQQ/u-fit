import 'package:injectable/injectable.dart';

import '../../../../core/error/typedef.dart';
import '../repositories/phone_events_repository.dart';

@lazySingleton
class HasNotificationAccessUseCase {
  const HasNotificationAccessUseCase({
    required IPhoneEventsRepository repository,
  }) : _repository = repository;

  final IPhoneEventsRepository _repository;

  ResultFuture<bool> call() => _repository.hasNotificationAccess();
}
