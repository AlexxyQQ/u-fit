import 'package:injectable/injectable.dart';

import '../../../../core/error/typedef.dart';
import '../../../../core/services/watch_link/domain/enums/watch_media_key.dart';
import '../repositories/phone_events_repository.dart';

@lazySingleton
class PressMediaKeyUseCase {
  const PressMediaKeyUseCase({required IPhoneEventsRepository repository})
    : _repository = repository;

  final IPhoneEventsRepository _repository;

  ResultFuture<void> call({required WatchMediaKey key}) =>
      _repository.pressMediaKey(key: key);
}
