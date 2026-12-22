import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/route_point.dart';

part 'route_point_model.freezed.dart';
part 'route_point_model.g.dart';

@freezed
abstract class RoutePointModel with _$RoutePointModel {
  const factory RoutePointModel({
    @JsonKey(name: 'lat') required double latitude,
    @JsonKey(name: 'lng') required double longitude,
    @JsonKey(name: 't') required int time,
  }) = _RoutePointModel;

  const RoutePointModel._();

  factory RoutePointModel.fromJson(Map<String, dynamic> json) =>
      _$RoutePointModelFromJson(json);

  factory RoutePointModel.fromEntity(RoutePoint point) => RoutePointModel(
    latitude: point.latitude,
    longitude: point.longitude,
    time: point.time.millisecondsSinceEpoch,
  );

  RoutePoint toEntity() => RoutePoint(
    latitude: latitude,
    longitude: longitude,
    time: DateTime.fromMillisecondsSinceEpoch(time),
  );
}
