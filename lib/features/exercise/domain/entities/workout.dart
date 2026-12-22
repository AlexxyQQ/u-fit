import 'package:freezed_annotation/freezed_annotation.dart';

import '../enums/distance_unit.dart';
import '../enums/pool_length.dart';
import '../enums/sport_kind.dart';
import 'route_point.dart';

part 'workout.freezed.dart';

@freezed
abstract class Workout with _$Workout {
  const factory Workout({
    required String id,
    required SportKind sport,
    required DateTime startedAt,
    required int seconds,
    required double meters,
    required int steps,
    required int calories,
    required bool saved,
    int? heartAverage,
    int? heartHigh,
    @Default(0) int laps,
    @Default(PoolLength.short) PoolLength pool,
    @Default(<RoutePoint>[]) List<RoutePoint> route,
    @Default(<int>[]) List<int> kilometreSplits,
    @Default(<int>[]) List<int> mileSplits,
    @Default(false) bool sharedToStrava,
  }) = _Workout;

  const Workout._();

  bool get hasHeart => heartAverage != null && heartHigh != null;

  List<int> splitsIn({required DistanceUnit unit}) =>
      unit == DistanceUnit.miles ? mileSplits : kilometreSplits;

  double distanceIn({required DistanceUnit unit}) => meters / unit.meters;
}
