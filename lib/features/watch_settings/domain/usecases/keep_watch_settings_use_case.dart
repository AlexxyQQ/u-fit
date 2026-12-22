import 'package:injectable/injectable.dart';

import '../../../../core/error/typedef.dart';
import '../repositories/watch_settings_repository.dart';

@lazySingleton
class KeepWatchSettingsUseCase {
  const KeepWatchSettingsUseCase({required IWatchSettingsRepository repository})
    : _repository = repository;
  final IWatchSettingsRepository _repository;
  ResultFuture<void> call() => _repository.keepWatchSettings();
}
