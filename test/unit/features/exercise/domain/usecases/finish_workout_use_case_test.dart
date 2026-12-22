import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/core/error/failure.dart';
import 'package:ultima_companion/features/exercise/domain/entities/workout.dart';
import 'package:ultima_companion/features/exercise/domain/enums/sport_kind.dart';
import 'package:ultima_companion/features/exercise/domain/repositories/workout_repository.dart';
import 'package:ultima_companion/features/exercise/domain/usecases/finish_workout_use_case.dart';

class _MockRepository extends Mock implements IWorkoutRepository {}

void main() {
  late _MockRepository repository;

  setUp(() {
    repository = _MockRepository();
  });

  final workout = Workout(
    id: '1',
    sport: SportKind.run,
    startedAt: DateTime(2026),
    seconds: 5,
    meters: 0,
    steps: 0,
    calories: 1,
    saved: false,
  );

  test('forwards to the repository', () async {
    when(
      () => repository.finishWorkout(),
    ).thenAnswer((_) async => Right<Failure, Workout>(workout));

    final result = await FinishWorkoutUseCase(repository: repository)();

    expect(result, Right<Failure, Workout>(workout));
    verify(() => repository.finishWorkout()).called(1);
  });

  test('passes failures through', () async {
    when(
      () => repository.finishWorkout(),
    ).thenAnswer((_) async => const Left(Failure.unknown()));

    final result = await FinishWorkoutUseCase(repository: repository)();

    expect(result, const Left<Failure, Object>(Failure.unknown()));
  });
}
