import 'dart:math' as math;

import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../../../../core/network/dio_exception_mapper.dart';
import '../../../../health/domain/entities/health_day.dart';
import '../../helpers/health_day_payload_encoder.dart';

@lazySingleton
class StravaApiDataSource {
  StravaApiDataSource({@Named('stravaDio') required Dio dio}) : _dio = dio;

  static const String activitiesPath = '/api/v3/activities';

  final Dio _dio;

  Future<Set<String>> uploadActivities({
    required String accessToken,
    required List<HealthDay> days,
    required Set<String> alreadySyncedDayKeys,
  }) async {
    final uploaded = <String>{};
    for (final day in days) {
      final steps = day.steps ?? 0;
      final distance = day.distanceMeters ?? 0;
      final calories = day.calories ?? 0;
      if (steps <= 0 && distance <= 0 && calories <= 0) {
        continue;
      }
      final key = HealthDayPayloadEncoder.dayKey(date: day.date);
      if (alreadySyncedDayKeys.contains(key)) {
        continue;
      }
      final elapsedSeconds = _estimateElapsedSeconds(
        steps: steps,
        distanceMeters: distance,
      );
      final startDate = DateTime.utc(
        day.date.year,
        day.date.month,
        day.date.day,
        8,
      );
      try {
        await _dio.post<Map<String, dynamic>>(
          activitiesPath,
          data: {
            'name': 'U-Fit Daily Activity ($key)',
            'type': 'Walk',
            'sport_type': 'Walk',
            'start_date_local': startDate.toIso8601String(),
            'elapsed_time': elapsedSeconds,
            'distance': distance.toDouble(),
            'description': _description(
              steps: steps,
              calories: calories,
              heartAverage: day.heartAverage,
            ),
          },
          options: Options(
            headers: {'Authorization': 'Bearer $accessToken'},
            contentType: Headers.formUrlEncodedContentType,
          ),
        );
        uploaded.add(key);
      } on DioException catch (error) {
        if (error.response?.statusCode == 409) {
          uploaded.add(key);
          continue;
        }
        throw mapDioException(exception: error);
      }
    }
    return uploaded;
  }

  int _estimateElapsedSeconds({
    required int steps,
    required int distanceMeters,
  }) {
    final fromSteps = steps > 0 ? (steps / 100 * 60).round() : 0;
    final fromDistance = distanceMeters > 0
        ? (distanceMeters / 1.3).round()
        : 0;
    final estimated = math.max(fromSteps, fromDistance);
    return estimated.clamp(60, 43200);
  }

  String _description({
    required int steps,
    required int calories,
    required int? heartAverage,
  }) {
    final parts = <String>[
      if (steps > 0) '$steps steps',
      if (calories > 0) '$calories kcal',
      if (heartAverage != null && heartAverage > 0) 'Avg HR $heartAverage bpm',
    ];
    return parts.isEmpty
        ? 'Synced from U-Fit'
        : 'Synced from U-Fit: ${parts.join(', ')}';
  }
}
