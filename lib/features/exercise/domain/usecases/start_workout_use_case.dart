import 'package:injectable/injectable.dart';

import '../../../../core/error/typedef.dart';
import '../entities/live_workout.dart';
import '../params/start_workout_params.dart';
import '../repositories/workout_repository.dart';

@lazySingleton
class StartWorkoutUseCase {
  const StartWorkoutUseCase({required IWorkoutRepository repository})
    : _repository = repository;

  final IWorkoutRepository _repository;

  ResultFuture<LiveWorkout> call({required StartWorkoutParams params}) =>
      _repository.startWorkout(params: params);
}
