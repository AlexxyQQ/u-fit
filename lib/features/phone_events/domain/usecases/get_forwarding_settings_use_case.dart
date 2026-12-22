import 'package:injectable/injectable.dart';

import '../entities/forwarding_settings.dart';
import '../repositories/phone_events_repository.dart';

@lazySingleton
class GetForwardingSettingsUseCase {
  const GetForwardingSettingsUseCase({
    required IPhoneEventsRepository repository,
  }) : _repository = repository;

  final IPhoneEventsRepository _repository;

  ForwardingSettings call() => _repository.readSettings();
}
