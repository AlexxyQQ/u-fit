import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/core/error/failure.dart';
import 'package:ultima_companion/features/exercise/domain/entities/workout.dart';
import 'package:ultima_companion/features/exercise/domain/repositories/workout_repository.dart';
import 'package:ultima_companion/features/exercise/domain/usecases/get_workouts_use_case.dart';

class _MockRepository extends Mock implements IWorkoutRepository {}

void main() {
  late _MockRepository repository;

  setUp(() {
    repository = _MockRepository();
  });

  test('forwards to the repository', () async {
    when(
      () => repository.getWorkouts(),
    ).thenAnswer((_) async => const Right(<Workout>[]));

    final result = await GetWorkoutsUseCase(repository: repository)();

    expect(result, const Right<Failure, List<Workout>>(<Workout>[]));
    verify(() => repository.getWorkouts()).called(1);
  });

  test('passes failures through', () async {
    when(
      () => repository.getWorkouts(),
    ).thenAnswer((_) async => const Left(Failure.unknown()));

    final result = await GetWorkoutsUseCase(repository: repository)();

    expect(result, const Left<Failure, List<Workout>>(Failure.unknown()));
  });
}
