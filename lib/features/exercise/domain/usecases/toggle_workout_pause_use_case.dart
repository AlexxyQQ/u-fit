import 'package:injectable/injectable.dart';

import '../../../../core/error/typedef.dart';
import '../entities/live_workout.dart';
import '../repositories/workout_repository.dart';

@lazySingleton
class ToggleWorkoutPauseUseCase {
  const ToggleWorkoutPauseUseCase({required IWorkoutRepository repository})
    : _repository = repository;

  final IWorkoutRepository _repository;

  ResultFuture<LiveWorkout> call() => _repository.togglePause();
}
