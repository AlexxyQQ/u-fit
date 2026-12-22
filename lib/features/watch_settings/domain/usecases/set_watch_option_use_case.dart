import 'package:injectable/injectable.dart';

import '../../../../core/error/typedef.dart';
import '../../../../core/services/watch_link/domain/enums/watch_option.dart';
import '../repositories/watch_settings_repository.dart';

@lazySingleton
class SetWatchOptionUseCase {
  const SetWatchOptionUseCase({required IWatchSettingsRepository repository})
    : _repository = repository;

  final IWatchSettingsRepository _repository;

  ResultFuture<List<int>> call({
    required WatchOption option,
    required List<int> values,
  }) => _repository.setOption(option: option, values: values);
}
