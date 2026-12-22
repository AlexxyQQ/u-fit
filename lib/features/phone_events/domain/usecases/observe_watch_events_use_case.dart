import 'package:injectable/injectable.dart';

import '../../../../core/services/watch_link/domain/entities/watch_protocol_event.dart';
import '../repositories/phone_events_repository.dart';

@lazySingleton
class ObserveWatchEventsUseCase {
  const ObserveWatchEventsUseCase({required IPhoneEventsRepository repository})
    : _repository = repository;

  final IPhoneEventsRepository _repository;

  Stream<WatchProtocolEvent> call() => _repository.watchEvents;
}
