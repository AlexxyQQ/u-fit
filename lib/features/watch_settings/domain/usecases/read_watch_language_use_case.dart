import 'package:injectable/injectable.dart';

import '../../../../core/error/typedef.dart';
import '../repositories/watch_settings_repository.dart';

@lazySingleton
class ReadWatchLanguageUseCase {
  const ReadWatchLanguageUseCase({required IWatchSettingsRepository repository})
    : _repository = repository;
  final IWatchSettingsRepository _repository;
  ResultFuture<({int current, Set<int> supported})> call() =>
      _repository.readLanguage();
}
