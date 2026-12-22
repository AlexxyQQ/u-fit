import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/workout.dart';
import '../../domain/enums/pool_length.dart';
import '../../domain/enums/sport_kind.dart';
import 'route_point_model.dart';

part 'workout_model.freezed.dart';
part 'workout_model.g.dart';

@freezed
abstract class WorkoutModel with _$WorkoutModel {
  @JsonSerializable(explicitToJson: true)
  const factory WorkoutModel({
    required String id,
    @JsonKey(unknownEnumValue: SportKind.free) required SportKind sport,
    required DateTime startedAt,
    required int seconds,
    required double meters,
    required int steps,
    required int calories,
    int? heartAverage,
    int? heartHigh,
    @Default(0) int laps,
    @Default(25) int pool,
    @Default(<RoutePointModel>[]) List<RoutePointModel> route,
    @JsonKey(name: 'kmSplits') @Default(<int>[]) List<int> kilometreSplits,
    @JsonKey(name: 'miSplits') @Default(<int>[]) List<int> mileSplits,
    @Default(false) bool saved,
    @JsonKey(name: 'strava') @Default(false) bool sharedToStrava,
  }) = _WorkoutModel;

  const WorkoutModel._();

  factory WorkoutModel.fromJson(Map<String, dynamic> json) =>
      _$WorkoutModelFromJson(json);

  factory WorkoutModel.fromEntity(Workout workout) => WorkoutModel(
    id: workout.id,
    sport: workout.sport,
    startedAt: workout.startedAt,
    seconds: workout.seconds,
    meters: workout.meters,
    steps: workout.steps,
    calories: workout.calories,
    heartAverage: workout.heartAverage,
    heartHigh: workout.heartHigh,
    laps: workout.laps,
    pool: workout.pool.meters,
    route: workout.route.map(RoutePointModel.fromEntity).toList(),
    kilometreSplits: workout.kilometreSplits,
    mileSplits: workout.mileSplits,
    saved: workout.saved,
    sharedToStrava: workout.sharedToStrava,
  );

  Workout toEntity() => Workout(
    id: id,
    sport: sport,
    startedAt: startedAt,
    seconds: seconds,
    meters: meters,
    steps: steps,
    calories: calories,
    heartAverage: heartAverage,
    heartHigh: heartHigh,
    laps: laps,
    pool: PoolLength.values.firstWhere(
      (length) => length.meters == pool,
      orElse: () => PoolLength.short,
    ),
    route: route.map((point) => point.toEntity()).toList(),
    kilometreSplits: kilometreSplits,
    mileSplits: mileSplits,
    saved: saved,
    sharedToStrava: sharedToStrava,
  );
}
