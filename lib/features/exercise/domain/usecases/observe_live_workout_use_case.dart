import 'package:injectable/injectable.dart';

import '../entities/live_workout.dart';
import '../repositories/workout_repository.dart';

@lazySingleton
class ObserveLiveWorkoutUseCase {
  const ObserveLiveWorkoutUseCase({required IWorkoutRepository repository})
    : _repository = repository;

  final IWorkoutRepository _repository;

  LiveWorkout? get current => _repository.currentLive;

  Stream<LiveWorkout?> call() => _repository.live;
}
