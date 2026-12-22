import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:ultima_companion/features/exercise/data/models/workout_model.dart';
import 'package:ultima_companion/features/exercise/domain/entities/route_point.dart';
import 'package:ultima_companion/features/exercise/domain/entities/workout.dart';
import 'package:ultima_companion/features/exercise/domain/enums/pool_length.dart';
import 'package:ultima_companion/features/exercise/domain/enums/sport_kind.dart';

void main() {
  final workout = Workout(
    id: '1',
    sport: SportKind.swim,
    startedAt: DateTime.utc(2026, 3, 4, 5, 6, 7),
    seconds: 600,
    meters: 500,
    steps: 12,
    calories: 70,
    saved: true,
    heartAverage: 120,
    heartHigh: 150,
    laps: 10,
    pool: PoolLength.long,
    route: [
      RoutePoint(
        latitude: 27.7,
        longitude: 85.3,
        time: DateTime.fromMillisecondsSinceEpoch(1000),
      ),
    ],
    kilometreSplits: const [300, 310],
    mileSplits: const [500],
    sharedToStrava: true,
  );

  test('writes the stored wire keys', () {
    final json = WorkoutModel.fromEntity(workout).toJson();

    expect(json['id'], '1');
    expect(json['sport'], 'swim');
    expect(json['startedAt'], '2026-03-04T05:06:07.000Z');
    expect(json['pool'], 50);
    expect(json['kmSplits'], [300, 310]);
    expect(json['miSplits'], [500]);
    expect(json['saved'], true);
    expect(json['strava'], true);
    expect(json['route'], [
      {'lat': 27.7, 'lng': 85.3, 't': 1000},
    ]);
  });

  test('round trips through encoded json', () {
    final encoded = jsonEncode(WorkoutModel.fromEntity(workout).toJson());
    final decoded = WorkoutModel.fromJson(
      jsonDecode(encoded) as Map<String, dynamic>,
    );

    expect(decoded.toEntity(), workout);
  });

  test('fills defaults for a minimal record', () {
    final model = WorkoutModel.fromJson(const {
      'id': '2',
      'sport': 'run',
      'startedAt': '2026-01-01T00:00:00.000Z',
      'seconds': 5,
      'meters': 0,
      'steps': 0,
      'calories': 1,
    });

    final entity = model.toEntity();
    expect(entity.saved, isFalse);
    expect(entity.pool, PoolLength.short);
    expect(entity.route, isEmpty);
    expect(entity.hasHeart, isFalse);
  });

  test('reads an unknown sport as free training', () {
    final model = WorkoutModel.fromJson(const {
      'id': '3',
      'sport': 'kite',
      'startedAt': '2026-01-01T00:00:00.000Z',
      'seconds': 5,
      'meters': 0,
      'steps': 0,
      'calories': 1,
    });

    expect(model.sport, SportKind.free);
  });
}
