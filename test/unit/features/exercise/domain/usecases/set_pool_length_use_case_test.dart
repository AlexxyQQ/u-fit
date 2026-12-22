import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/core/error/failure.dart';
import 'package:ultima_companion/features/exercise/domain/entities/live_workout.dart';
import 'package:ultima_companion/features/exercise/domain/enums/pool_length.dart';
import 'package:ultima_companion/features/exercise/domain/enums/sport_kind.dart';
import 'package:ultima_companion/features/exercise/domain/enums/workout_phase.dart';
import 'package:ultima_companion/features/exercise/domain/repositories/workout_repository.dart';
import 'package:ultima_companion/features/exercise/domain/usecases/set_pool_length_use_case.dart';

class _MockRepository extends Mock implements IWorkoutRepository {}

void main() {
  late _MockRepository repository;
  final live = LiveWorkout(
    sport: SportKind.swim,
    startedAt: DateTime(2026),
    seconds: 5,
    phase: WorkoutPhase.running,
    meters: 0,
    steps: 0,
    calories: 1,
    pool: PoolLength.long,
  );

  setUpAll(() {
    registerFallbackValue(PoolLength.short);
  });

  setUp(() {
    repository = _MockRepository();
  });

  test('forwards the pool to the repository', () async {
    when(
      () => repository.setPoolLength(pool: any(named: 'pool')),
    ).thenAnswer((_) async => Right<Failure, LiveWorkout>(live));

    final result = await SetPoolLengthUseCase(repository: repository)(
      pool: PoolLength.long,
    );

    expect(result, Right<Failure, LiveWorkout>(live));
    verify(() => repository.setPoolLength(pool: PoolLength.long)).called(1);
  });

  test('passes failures through', () async {
    when(
      () => repository.setPoolLength(pool: any(named: 'pool')),
    ).thenAnswer((_) async => const Left(Failure.unknown()));

    final result = await SetPoolLengthUseCase(repository: repository)(
      pool: PoolLength.short,
    );

    expect(result, const Left<Failure, LiveWorkout>(Failure.unknown()));
  });
}
