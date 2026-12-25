import 'package:injectable/injectable.dart';

import '../../../../core/error/typedef.dart';
import '../repositories/workout_repository.dart';

@lazySingleton
class DeleteWorkoutUseCase {
  const DeleteWorkoutUseCase({required IWorkoutRepository repository})
    : _repository = repository;

  final IWorkoutRepository _repository;

  ResultFuture<void> call({required String id}) =>
      _repository.deleteWorkout(id: id);
}
