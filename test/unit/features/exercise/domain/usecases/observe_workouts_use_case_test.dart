import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/features/exercise/domain/entities/workout.dart';
import 'package:ultima_companion/features/exercise/domain/repositories/workout_repository.dart';
import 'package:ultima_companion/features/exercise/domain/usecases/observe_workouts_use_case.dart';

class _MockRepository extends Mock implements IWorkoutRepository {}

void main() {
  test('exposes the changes stream of the repository', () {
    final repository = _MockRepository();
    when(() => repository.changes).thenAnswer(
      (_) => Stream<List<Workout>>.fromIterable([const <Workout>[]]),
    );

    final stream = ObserveWorkoutsUseCase(repository: repository)();

    expect(stream, emits(const <Workout>[]));
  });
}
