import 'package:injectable/injectable.dart';

import '../../../../core/error/typedef.dart';
import '../../../../core/services/watch_link/domain/enums/watch_option.dart';
import '../repositories/watch_settings_repository.dart';

@lazySingleton
class ReadWatchOptionUseCase {
  const ReadWatchOptionUseCase({required IWatchSettingsRepository repository})
    : _repository = repository;

  final IWatchSettingsRepository _repository;

  ResultFuture<List<int>> call({required WatchOption option}) =>
      _repository.readOption(option: option);
}
