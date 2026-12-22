import 'package:injectable/injectable.dart';

import '../../../../core/error/typedef.dart';
import '../repositories/phone_events_repository.dart';

@lazySingleton
class RejectCallFromWatchUseCase {
  const RejectCallFromWatchUseCase({required IPhoneEventsRepository repository})
    : _repository = repository;

  final IPhoneEventsRepository _repository;

  ResultFuture<void> call() => _repository.endPhoneCall();
}
