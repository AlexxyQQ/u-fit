import 'package:injectable/injectable.dart';

import '../../../../core/error/typedef.dart';
import '../repositories/watch_settings_repository.dart';

@lazySingleton
class SetDisplayTimeUseCase {
  const SetDisplayTimeUseCase({required IWatchSettingsRepository repository})
    : _repository = repository;
  final IWatchSettingsRepository _repository;
  ResultFuture<int> call({required int seconds}) =>
      _repository.setDisplayTime(seconds: seconds);
}
