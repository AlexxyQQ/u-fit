import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/core/error/failure.dart';
import 'package:ultima_companion/features/exercise/domain/entities/live_workout.dart';
import 'package:ultima_companion/features/exercise/domain/enums/sport_kind.dart';
import 'package:ultima_companion/features/exercise/domain/enums/workout_phase.dart';
import 'package:ultima_companion/features/exercise/domain/params/start_workout_params.dart';
import 'package:ultima_companion/features/exercise/domain/repositories/workout_repository.dart';
import 'package:ultima_companion/features/exercise/domain/usecases/start_workout_use_case.dart';

class _MockRepository extends Mock implements IWorkoutRepository {}

void main() {
  late _MockRepository repository;
  const params = StartWorkoutParams(sport: SportKind.walk, weightKg: 64);
  final live = LiveWorkout(
    sport: SportKind.walk,
    startedAt: DateTime(2026),
    seconds: 0,
    phase: WorkoutPhase.running,
    meters: 0,
    steps: 0,
    calories: 0,
  );

  setUpAll(() {
    registerFallbackValue(params);
  });

  setUp(() {
    repository = _MockRepository();
  });

  test('forwards the params to the repository', () async {
    when(
      () => repository.startWorkout(params: any(named: 'params')),
    ).thenAnswer((_) async => Right<Failure, LiveWorkout>(live));

    final result = await StartWorkoutUseCase(repository: repository)(
      params: params,
    );

    expect(result, Right<Failure, LiveWorkout>(live));
    verify(() => repository.startWorkout(params: params)).called(1);
  });

  test('passes failures through', () async {
    when(
      () => repository.startWorkout(params: any(named: 'params')),
    ).thenAnswer((_) async => const Left(Failure.unknown()));

    final result = await StartWorkoutUseCase(repository: repository)(
      params: params,
    );

    expect(result, const Left<Failure, LiveWorkout>(Failure.unknown()));
  });
}
