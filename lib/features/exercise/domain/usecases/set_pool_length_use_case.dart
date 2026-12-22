import 'package:injectable/injectable.dart';

import '../../../../core/error/typedef.dart';
import '../entities/live_workout.dart';
import '../enums/pool_length.dart';
import '../repositories/workout_repository.dart';

@lazySingleton
class SetPoolLengthUseCase {
  const SetPoolLengthUseCase({required IWorkoutRepository repository})
    : _repository = repository;

  final IWorkoutRepository _repository;

  ResultFuture<LiveWorkout> call({required PoolLength pool}) =>
      _repository.setPoolLength(pool: pool);
}
