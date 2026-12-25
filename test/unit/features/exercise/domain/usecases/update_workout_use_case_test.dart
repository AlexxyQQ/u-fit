import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/core/error/failure.dart';
import 'package:ultima_companion/features/exercise/domain/entities/workout.dart';
import 'package:ultima_companion/features/exercise/domain/enums/sport_kind.dart';
import 'package:ultima_companion/features/exercise/domain/repositories/workout_repository.dart';
import 'package:ultima_companion/features/exercise/domain/usecases/update_workout_use_case.dart';

class _MockRepository extends Mock implements IWorkoutRepository {}

void main() {
  final workout = Workout(
    id: '1',
    sport: SportKind.run,
    startedAt: DateTime(2026),
    seconds: 5,
    meters: 0,
    steps: 0,
    calories: 1,
    saved: true,
  );

  test('forwards the workout and passes failures through', () async {
    final repository = _MockRepository();
    when(
      () => repository.updateWorkout(workout: workout),
    ).thenAnswer((_) async => Right<Failure, Workout>(workout));
    final useCase = UpdateWorkoutUseCase(repository: repository);

    expect(await useCase(workout: workout), Right<Failure, Workout>(workout));

    when(
      () => repository.updateWorkout(workout: workout),
    ).thenAnswer((_) async => const Left(Failure.unknown()));

    expect(
      await useCase(workout: workout),
      const Left<Failure, Object>(Failure.unknown()),
    );
  });
}
