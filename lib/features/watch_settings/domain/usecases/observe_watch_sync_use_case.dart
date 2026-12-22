import 'package:injectable/injectable.dart';

import '../entities/watch_sync_status.dart';
import '../repositories/watch_settings_repository.dart';

@lazySingleton
class ObserveWatchSyncUseCase {
  const ObserveWatchSyncUseCase({required IWatchSettingsRepository repository})
    : _repository = repository;

  final IWatchSettingsRepository _repository;

  Stream<WatchSyncStatus> call() => _repository.syncStatus;
}
