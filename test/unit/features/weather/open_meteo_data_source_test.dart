import 'package:flutter_test/flutter_test.dart';
import 'package:ultima_companion/core/error/app_exception.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/watch_weather.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/watch_condition.dart';
import 'package:ultima_companion/features/weather/data/data_sources/remote/open_meteo_data_source.dart';

void main() {
  test('parses a forecast and maps weather codes', () {
    final weather = OpenMeteoDataSource.parse(
      city: 'Pokhara',
      json: {
        'current': {'temperature_2m': 18.4, 'weather_code': 61},
        'daily': {
          'weather_code': [0, 73],
          'temperature_2m_max': [24, 20.5],
          'temperature_2m_min': [9, 8],
          'sunrise': ['2026-12-08T06:42'],
          'sunset': ['2026-12-08T17:09'],
        },
      },
    );
    expect(weather.condition, WatchCondition.rainy);
    expect(weather.sunrise, 402);
    expect(weather.days, const [
      WatchForecastDay(condition: WatchCondition.sunny, low: 9, high: 24),
      WatchForecastDay(condition: WatchCondition.snowy, low: 8, high: 20.5),
    ]);
    expect(OpenMeteoDataSource.condition(code: 3), WatchCondition.overcast);
    expect(OpenMeteoDataSource.condition(code: 95), WatchCondition.rainy);
  });

  test('rejects an unexpected reply', () {
    expect(
      () => OpenMeteoDataSource.parse(city: 'x', json: {'current': 1}),
      throwsA(isA<ParseException>()),
    );
  });

  test('names a location by its time zone city', () {
    expect(
      OpenMeteoDataSource.placeOf(json: {'timezone': 'America/New_York'}),
      'New York',
    );
    expect(OpenMeteoDataSource.placeOf(json: {}), '');
  });
}
