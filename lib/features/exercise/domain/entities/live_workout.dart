import 'package:freezed_annotation/freezed_annotation.dart';

import '../enums/pool_length.dart';
import '../enums/sport_kind.dart';
import '../enums/workout_phase.dart';
import 'route_point.dart';

part 'live_workout.freezed.dart';

@freezed
abstract class LiveWorkout with _$LiveWorkout {
  const factory LiveWorkout({
    required SportKind sport,
    required DateTime startedAt,
    required int seconds,
    required WorkoutPhase phase,
    required double meters,
    required int steps,
    required int calories,
    int? heartRate,
    @Default(0) int laps,
    @Default(PoolLength.short) PoolLength pool,
    @Default(<RoutePoint>[]) List<RoutePoint> route,
    @Default(false) bool locating,
  }) = _LiveWorkout;

  const LiveWorkout._();

  bool get isPaused => phase == WorkoutPhase.paused;

  bool get canFinish => seconds >= 1;
}
