import 'package:injectable/injectable.dart';

import '../entities/workout.dart';
import '../repositories/workout_repository.dart';

@lazySingleton
class ObserveWorkoutsUseCase {
  const ObserveWorkoutsUseCase({required IWorkoutRepository repository})
    : _repository = repository;

  final IWorkoutRepository _repository;

  Stream<List<Workout>> call() => _repository.changes;
}
