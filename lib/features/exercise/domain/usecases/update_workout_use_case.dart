import 'package:injectable/injectable.dart';

import '../../../../core/error/typedef.dart';
import '../entities/workout.dart';
import '../repositories/workout_repository.dart';

@lazySingleton
class UpdateWorkoutUseCase {
  const UpdateWorkoutUseCase({required IWorkoutRepository repository})
    : _repository = repository;

  final IWorkoutRepository _repository;

  ResultFuture<Workout> call({required Workout workout}) =>
      _repository.updateWorkout(workout: workout);
}
