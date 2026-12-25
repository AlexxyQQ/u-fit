import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/features/exercise/domain/usecases/delete_workout_use_case.dart';
import 'package:ultima_companion/features/exercise/domain/usecases/update_workout_use_case.dart';

class MockUpdateWorkout extends Mock implements UpdateWorkoutUseCase {}

class MockDeleteWorkout extends Mock implements DeleteWorkoutUseCase {}
