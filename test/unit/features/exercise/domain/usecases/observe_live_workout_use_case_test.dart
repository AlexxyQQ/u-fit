import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/features/exercise/domain/entities/live_workout.dart';
import 'package:ultima_companion/features/exercise/domain/enums/sport_kind.dart';
import 'package:ultima_companion/features/exercise/domain/enums/workout_phase.dart';
import 'package:ultima_companion/features/exercise/domain/repositories/workout_repository.dart';
import 'package:ultima_companion/features/exercise/domain/usecases/observe_live_workout_use_case.dart';

class _MockRepository extends Mock implements IWorkoutRepository {}

void main() {
  late _MockRepository repository;
  final live = LiveWorkout(
    sport: SportKind.run,
    startedAt: DateTime(2026),
    seconds: 5,
    phase: WorkoutPhase.running,
    meters: 0,
    steps: 0,
    calories: 1,
  );

  setUp(() {
    repository = _MockRepository();
  });

  test('exposes the live stream of the repository', () {
    when(
      () => repository.live,
    ).thenAnswer((_) => Stream<LiveWorkout?>.fromIterable([live, null]));

    final stream = ObserveLiveWorkoutUseCase(repository: repository)();

    expect(stream, emitsInOrder([live, null]));
  });

  test('exposes the current live workout', () {
    when(() => repository.currentLive).thenReturn(live);

    expect(ObserveLiveWorkoutUseCase(repository: repository).current, live);
  });
}
