import 'package:freezed_annotation/freezed_annotation.dart';

part 'route_point.freezed.dart';

@freezed
abstract class RoutePoint with _$RoutePoint {
  const factory RoutePoint({
    required double latitude,
    required double longitude,
    required DateTime time,
  }) = _RoutePoint;
}
