import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/core/error/failure.dart';
import 'package:ultima_companion/features/exercise/domain/repositories/workout_repository.dart';
import 'package:ultima_companion/features/exercise/domain/usecases/delete_workout_use_case.dart';

class _MockRepository extends Mock implements IWorkoutRepository {}

void main() {
  test('forwards the id and passes failures through', () async {
    final repository = _MockRepository();
    when(
      () => repository.deleteWorkout(id: '1'),
    ).thenAnswer((_) async => const Right<Failure, void>(null));
    final useCase = DeleteWorkoutUseCase(repository: repository);

    expect((await useCase(id: '1')).isRight(), isTrue);
    verify(() => repository.deleteWorkout(id: '1')).called(1);

    when(
      () => repository.deleteWorkout(id: '1'),
    ).thenAnswer((_) async => const Left(Failure.unknown()));

    expect(
      await useCase(id: '1'),
      const Left<Failure, void>(Failure.unknown()),
    );
  });
}
