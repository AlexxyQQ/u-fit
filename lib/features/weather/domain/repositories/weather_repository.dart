import '../../../../core/error/typedef.dart';
import '../../../../core/services/watch_link/domain/entities/watch_weather.dart';
import '../enums/weather_interval.dart';
import '../enums/weather_source.dart';

abstract interface class IWeatherRepository {
  String? readCity();

  ({WeatherSource source, bool auto, WeatherInterval interval}) readSchedule();

  ResultFuture<void> saveSchedule({
    required WeatherSource source,
    required bool auto,
    required WeatherInterval interval,
  });

  Stream<void> get watchRequests;

  Stream<void> get moves;

  ResultFuture<WatchWeather> fetch({required String city});

  ResultFuture<WatchWeather> fetchHere();

  DateTime? readAttempt();

  Stream<bool> get automaticHeld;

  ResultFuture<void> sendToWatch({
    required WatchWeather weather,
    required bool automatic,
  });
}
