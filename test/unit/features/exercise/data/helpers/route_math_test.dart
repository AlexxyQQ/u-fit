import 'package:flutter_test/flutter_test.dart';
import 'package:ultima_companion/features/exercise/data/helpers/route_math.dart';
import 'package:ultima_companion/features/exercise/domain/entities/route_point.dart';

void main() {
  RoutePoint point(double latitude, double longitude) => RoutePoint(
    latitude: latitude,
    longitude: longitude,
    time: DateTime.utc(2026),
  );

  test('measures a degree of latitude as about 111 km', () {
    final meters = RouteMath.distance(from: point(0, 0), to: point(1, 0));

    expect(meters, closeTo(111195, 50));
  });

  test('downsamples keeping the first and last points', () {
    final points = [for (var i = 0; i < 1200; i++) point(i.toDouble(), 0)];

    final result = RouteMath.downsample(points: points, limit: 500);

    expect(result, hasLength(500));
    expect(result.first, points.first);
    expect(result.last, points.last);
  });

  test('keeps short routes untouched', () {
    final points = [point(0, 0), point(1, 1)];

    expect(RouteMath.downsample(points: points, limit: 500), points);
  });

  test('splits at each whole unit using interpolated times', () {
    final result = RouteMath.splits(
      cumulativeMeters: const [0, 1500, 2500],
      seconds: const [0, 450, 750],
      unitMeters: 1000,
    );

    expect(result, [300, 300]);
  });

  test('has no splits before the first whole unit', () {
    final result = RouteMath.splits(
      cumulativeMeters: const [0, 900],
      seconds: const [0, 300],
      unitMeters: 1000,
    );

    expect(result, isEmpty);
  });
}
