import 'package:injectable/injectable.dart';

import '../../../../core/error/typedef.dart';
import '../entities/workout.dart';
import '../repositories/workout_repository.dart';

@lazySingleton
class ShareWorkoutToStravaUseCase {
  const ShareWorkoutToStravaUseCase({required IWorkoutRepository repository})
    : _repository = repository;

  final IWorkoutRepository _repository;

  ResultFuture<Workout> call({required String id}) =>
      _repository.shareToStrava(id: id);
}
