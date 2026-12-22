import 'package:injectable/injectable.dart';
import '../../../../core/error/typedef.dart';
import '../repositories/watch_settings_repository.dart';

@lazySingleton
class SetWatchUnitsUseCase {
  const SetWatchUnitsUseCase({required IWatchSettingsRepository repository})
    : _repository = repository;
  final IWatchSettingsRepository _repository;
  ResultFuture<int> call({required int value}) =>
      _repository.setUnits(value: value);
}
