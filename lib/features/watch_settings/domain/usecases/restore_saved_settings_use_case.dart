import 'package:injectable/injectable.dart';

import '../../../../core/error/typedef.dart';
import '../repositories/watch_settings_repository.dart';

@lazySingleton
class RestoreSavedSettingsUseCase {
  const RestoreSavedSettingsUseCase({
    required IWatchSettingsRepository repository,
  }) : _repository = repository;
  final IWatchSettingsRepository _repository;
  ResultFuture<({int sent, int failed})> call() =>
      _repository.restoreSavedSettings();
}
