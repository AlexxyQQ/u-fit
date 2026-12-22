import 'dart:math' as math;

import '../../domain/entities/route_point.dart';

abstract final class RouteMath {
  static const double earthRadiusMeters = 6371008.8;

  static double distance({required RoutePoint from, required RoutePoint to}) {
    final fromLatitude = _radians(from.latitude);
    final toLatitude = _radians(to.latitude);
    final deltaLatitude = toLatitude - fromLatitude;
    final deltaLongitude = _radians(to.longitude - from.longitude);
    final a =
        math.pow(math.sin(deltaLatitude / 2), 2) +
        math.cos(fromLatitude) *
            math.cos(toLatitude) *
            math.pow(math.sin(deltaLongitude / 2), 2);
    return 2 * earthRadiusMeters * math.asin(math.min(1, math.sqrt(a)));
  }

  static List<RoutePoint> downsample({
    required List<RoutePoint> points,
    required int limit,
  }) {
    if (points.length <= limit || limit < 2) {
      return List<RoutePoint>.of(points);
    }
    final last = points.length - 1;
    return [
      for (var i = 0; i < limit; i++) points[(i * last / (limit - 1)).round()],
    ];
  }

  static List<int> splits({
    required List<double> cumulativeMeters,
    required List<int> seconds,
    required double unitMeters,
  }) {
    final result = <int>[];
    if (cumulativeMeters.length < 2) {
      return result;
    }
    var target = unitMeters;
    var previousTime = seconds.first.toDouble();
    for (var i = 1; i < cumulativeMeters.length; i++) {
      final from = cumulativeMeters[i - 1];
      final to = cumulativeMeters[i];
      while (to > from && to >= target) {
        final fraction = (target - from) / (to - from);
        final time = seconds[i - 1] + (seconds[i] - seconds[i - 1]) * fraction;
        result.add((time - previousTime).round());
        previousTime = time;
        target += unitMeters;
      }
    }
    return result;
  }

  static double _radians(double degrees) => degrees * math.pi / 180;
}
