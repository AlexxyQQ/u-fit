import 'package:injectable/injectable.dart';

import '../../../../core/error/typedef.dart';
import '../repositories/watch_settings_repository.dart';

@lazySingleton
class SetWatchLanguageUseCase {
  const SetWatchLanguageUseCase({required IWatchSettingsRepository repository})
    : _repository = repository;

  final IWatchSettingsRepository _repository;

  ResultFuture<void> call({required int value}) =>
      _repository.setLanguage(value: value);
}
