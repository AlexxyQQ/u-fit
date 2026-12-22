import 'package:injectable/injectable.dart';

import '../../../../core/error/typedef.dart';
import '../entities/forwarding_settings.dart';
import '../repositories/phone_events_repository.dart';

@lazySingleton
class SetForwardingSettingsUseCase {
  const SetForwardingSettingsUseCase({
    required IPhoneEventsRepository repository,
  }) : _repository = repository;

  final IPhoneEventsRepository _repository;

  ResultFuture<void> call({required ForwardingSettings settings}) =>
      _repository.saveSettings(settings: settings);
}
