import 'package:injectable/injectable.dart';

import '../../../../core/error/typedef.dart';
import '../../../../core/services/watch_link/domain/entities/watch_alarm.dart';
import '../repositories/watch_settings_repository.dart';

@lazySingleton
class ReadAlarmsUseCase {
  const ReadAlarmsUseCase({required IWatchSettingsRepository repository})
    : _repository = repository;

  final IWatchSettingsRepository _repository;

  ResultFuture<List<WatchAlarm>> call() => _repository.readAlarms();
}
