import '../../../../core/error/typedef.dart';
import '../entities/live_workout.dart';
import '../entities/workout.dart';
import '../enums/pool_length.dart';
import '../params/start_workout_params.dart';

abstract interface class IWorkoutRepository {
  Stream<LiveWorkout?> get live;

  LiveWorkout? get currentLive;

  Stream<List<Workout>> get changes;

  ResultFuture<List<Workout>> getWorkouts();

  ResultFuture<Workout> getWorkout({required String id});

  ResultFuture<LiveWorkout> startWorkout({required StartWorkoutParams params});

  ResultFuture<LiveWorkout> togglePause();

  ResultFuture<LiveWorkout> changeLaps({required int delta});

  ResultFuture<LiveWorkout> setPoolLength({required PoolLength pool});

  ResultFuture<Workout> finishWorkout();

  ResultFuture<Workout> saveWorkout({required String id});

  ResultFuture<Workout> shareToStrava({required String id});

  ResultFuture<Workout> updateWorkout({required Workout workout});

  ResultFuture<void> deleteWorkout({required String id});
}
