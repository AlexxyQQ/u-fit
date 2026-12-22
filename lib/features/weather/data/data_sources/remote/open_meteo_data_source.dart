import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../../../../core/error/app_exception.dart';
import '../../../../../core/network/dio_exception_mapper.dart';
import '../../../../../core/network/network_module.dart';
import '../../../../../core/services/watch_link/domain/entities/watch_weather.dart';
import '../../../../../core/services/watch_link/domain/enums/watch_condition.dart';

@lazySingleton
class OpenMeteoDataSource {
  OpenMeteoDataSource();

  // Not the app's Dio: that one attaches our own sign-in tokens.
  final Dio _dio = buildBaseDio(baseUrl: 'https://api.open-meteo.com');

  Future<WatchWeather> fetch({required String city}) async {
    try {
      final found = await _dio.get<Object?>(
        'https://geocoding-api.open-meteo.com/v1/search',
        queryParameters: {'name': city, 'count': 1},
      );
      final place = switch (found.data) {
        {
          'results': [
            final Map<String, Object?> first &&
                {
                  'latitude': final num latitude,
                  'longitude': final num longitude,
                },
            ...,
          ],
        } =>
          (
            latitude: latitude.toDouble(),
            longitude: longitude.toDouble(),
            name: switch (first['name']) {
              final String name => name,
              _ => city,
            },
          ),
        _ => throw const NotFoundException(debugMessage: 'Unknown city'),
      };
      return await fetchAt(
        latitude: place.latitude,
        longitude: place.longitude,
        name: place.name,
      );
    } on DioException catch (e) {
      throw mapDioException(exception: e);
    }
  }

  Future<WatchWeather> fetchAt({
    required double latitude,
    required double longitude,
    required String? name,
  }) async {
    try {
      final forecast = await _dio.get<Object?>(
        '/v1/forecast',
        queryParameters: {
          'latitude': latitude,
          'longitude': longitude,
          'current': 'temperature_2m,weather_code',
          'daily':
              'weather_code,temperature_2m_max,temperature_2m_min,'
              'sunrise,sunset',
          'timezone': 'auto',
          'forecast_days': 7,
        },
      );
      return parse(
        city: name ?? placeOf(json: forecast.data),
        json: forecast.data,
      );
    } on DioException catch (e) {
      throw mapDioException(exception: e);
    }
  }

  static String placeOf({required Object? json}) => switch (json) {
    {'timezone': final String zone} =>
      zone.split('/').last.replaceAll('_', ' '),
    _ => '',
  };

  static WatchWeather parse({required String city, required Object? json}) {
    if (json case {
      'current': {
        'temperature_2m': final num temperature,
        'weather_code': final num code,
      },
      'daily': {
        'weather_code': final List<Object?> codes,
        'temperature_2m_max': final List<Object?> highs,
        'temperature_2m_min': final List<Object?> lows,
        'sunrise': [final String sunrise, ...],
        'sunset': [final String sunset, ...],
      },
    }) {
      return WatchWeather(
        city: city,
        condition: condition(code: code.toInt()),
        temperature: temperature.toDouble(),
        sunrise: _minutes(sunrise),
        sunset: _minutes(sunset),
        days: [
          for (var i = 0; i < codes.length; i++)
            if ((codes[i], lows.elementAtOrNull(i), highs.elementAtOrNull(i))
                case (final num code, final num low, final num high))
              WatchForecastDay(
                condition: condition(code: code.toInt()),
                low: low.toDouble(),
                high: high.toDouble(),
              ),
        ],
      );
    }
    throw const ParseException(debugMessage: 'Unexpected weather reply');
  }

  /// WMO weather codes to the pictures the watch has.
  static WatchCondition condition({required int code}) => switch (code) {
    0 || 1 => WatchCondition.sunny,
    2 => WatchCondition.cloudy,
    45 || 48 => WatchCondition.foggy,
    >= 71 && <= 77 || 85 || 86 => WatchCondition.snowy,
    >= 51 => WatchCondition.rainy,
    _ => WatchCondition.overcast,
  };

  // Times arrive as 2026-12-08T06:42.
  static int _minutes(String time) {
    final parsed = DateTime.tryParse(time);
    return parsed == null ? 0 : parsed.hour * 60 + parsed.minute;
  }
}
