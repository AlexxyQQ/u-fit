import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/core/error/failure.dart';
import 'package:ultima_companion/features/exercise/domain/entities/workout.dart';
import 'package:ultima_companion/features/exercise/domain/enums/sport_kind.dart';
import 'package:ultima_companion/features/exercise/domain/repositories/workout_repository.dart';
import 'package:ultima_companion/features/exercise/domain/usecases/share_workout_to_strava_use_case.dart';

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
      () => repository.shareToStrava(id: any(named: 'id')),
    ).thenAnswer((_) async => Right<Failure, Workout>(workout));

    final result = await ShareWorkoutToStravaUseCase(repository: repository)(
      id: '1',
    );

    expect(result, Right<Failure, Workout>(workout));
    verify(() => repository.shareToStrava(id: '1')).called(1);
  });

  test('passes failures through', () async {
    when(
      () => repository.shareToStrava(id: any(named: 'id')),
    ).thenAnswer((_) async => const Left(Failure.unknown()));

    final result = await ShareWorkoutToStravaUseCase(repository: repository)(
      id: '1',
    );

    expect(result, const Left<Failure, Object>(Failure.unknown()));
  });
}
