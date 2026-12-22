import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/core/error/failure.dart';
import 'package:ultima_companion/features/exercise/domain/entities/live_workout.dart';
import 'package:ultima_companion/features/exercise/domain/enums/sport_kind.dart';
import 'package:ultima_companion/features/exercise/domain/enums/workout_phase.dart';
import 'package:ultima_companion/features/exercise/domain/repositories/workout_repository.dart';
import 'package:ultima_companion/features/exercise/domain/usecases/toggle_workout_pause_use_case.dart';

class _MockRepository extends Mock implements IWorkoutRepository {}

void main() {
  late _MockRepository repository;

  setUp(() {
    repository = _MockRepository();
  });

  final live = LiveWorkout(
    sport: SportKind.run,
    startedAt: DateTime(2026),
    seconds: 5,
    phase: WorkoutPhase.running,
    meters: 0,
    steps: 0,
    calories: 1,
  );

  test('forwards to the repository', () async {
    when(
      () => repository.togglePause(),
    ).thenAnswer((_) async => Right<Failure, LiveWorkout>(live));

    final result = await ToggleWorkoutPauseUseCase(repository: repository)();

    expect(result, Right<Failure, LiveWorkout>(live));
    verify(() => repository.togglePause()).called(1);
  });

  test('passes failures through', () async {
    when(
      () => repository.togglePause(),
    ).thenAnswer((_) async => const Left(Failure.unknown()));

    final result = await ToggleWorkoutPauseUseCase(repository: repository)();

    expect(result, const Left<Failure, Object>(Failure.unknown()));
  });
}
