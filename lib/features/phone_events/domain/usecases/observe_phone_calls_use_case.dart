import 'package:injectable/injectable.dart';

import '../../../../core/services/phone_capture/domain/entities/phone_call.dart';
import '../repositories/phone_events_repository.dart';

@lazySingleton
class ObservePhoneCallsUseCase {
  const ObservePhoneCallsUseCase({required IPhoneEventsRepository repository})
    : _repository = repository;

  final IPhoneEventsRepository _repository;

  Stream<PhoneCall> call() => _repository.calls;
}
