import 'package:injectable/injectable.dart';

import '../../../../core/error/typedef.dart';
import '../entities/workout.dart';
import '../repositories/workout_repository.dart';

@lazySingleton
class SaveWorkoutUseCase {
  const SaveWorkoutUseCase({required IWorkoutRepository repository})
    : _repository = repository;

  final IWorkoutRepository _repository;

  ResultFuture<Workout> call({required String id}) =>
      _repository.saveWorkout(id: id);
}
