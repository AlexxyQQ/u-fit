part of 'exercise_bloc.dart';

sealed class ExerciseEvent extends Equatable {
  const ExerciseEvent();

  @override
  List<Object?> get props => [];
}

final class ExerciseStarted extends ExerciseEvent {
  const ExerciseStarted();
}

final class ExerciseRetried extends ExerciseEvent {
  const ExerciseRetried();
}

final class ExerciseSportPicked extends ExerciseEvent {
  const ExerciseSportPicked(this.sport);

  final SportKind sport;

  @override
  List<Object?> get props => [sport];
}

final class ExerciseSortPicked extends ExerciseEvent {
  const ExerciseSortPicked(this.sort);

  final WorkoutSort sort;

  @override
  List<Object?> get props => [sort];
}

final class ExerciseStartRequested extends ExerciseEvent {
  const ExerciseStartRequested();
}

final class ExerciseWorkoutsChanged extends ExerciseEvent {
  const ExerciseWorkoutsChanged(this.workouts);

  final List<Workout> workouts;

  @override
  List<Object?> get props => [workouts];
}

final class ExerciseLiveChanged extends ExerciseEvent {
  const ExerciseLiveChanged(this.live);

  final LiveWorkout? live;

  @override
  List<Object?> get props => [live];
}
