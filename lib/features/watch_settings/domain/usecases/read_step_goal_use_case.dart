import 'package:injectable/injectable.dart';

import '../../../../core/error/typedef.dart';
import '../repositories/watch_settings_repository.dart';

@lazySingleton
class ReadStepGoalUseCase {
  const ReadStepGoalUseCase({required IWatchSettingsRepository repository})
    : _repository = repository;
  final IWatchSettingsRepository _repository;
  ResultFuture<int> call() => _repository.readStepGoal();
}
