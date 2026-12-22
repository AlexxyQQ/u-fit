import 'package:injectable/injectable.dart';

import '../../../../core/error/typedef.dart';
import '../../../../core/services/watch_link/domain/entities/watch_alarm.dart';
import '../repositories/watch_settings_repository.dart';

@lazySingleton
class SaveAlarmUseCase {
  const SaveAlarmUseCase({required IWatchSettingsRepository repository})
    : _repository = repository;

  final IWatchSettingsRepository _repository;

  ResultFuture<void> call({required WatchAlarm alarm}) =>
      _repository.saveAlarm(alarm: alarm);
}
