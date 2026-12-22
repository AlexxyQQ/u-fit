import 'package:injectable/injectable.dart';
import '../../../../core/error/typedef.dart';
import '../repositories/watch_settings_repository.dart';

@lazySingleton
class SetTimeFormatUseCase {
  const SetTimeFormatUseCase({required IWatchSettingsRepository repository})
    : _repository = repository;
  final IWatchSettingsRepository _repository;
  ResultFuture<int> call({required int value}) =>
      _repository.setTimeFormat(value: value);
}
