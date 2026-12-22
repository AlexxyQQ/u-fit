import 'package:injectable/injectable.dart';

import '../../../../core/error/typedef.dart';
import '../enums/weather_interval.dart';
import '../enums/weather_source.dart';
import '../repositories/weather_repository.dart';

@lazySingleton
class SaveWeatherScheduleUseCase {
  const SaveWeatherScheduleUseCase({required IWeatherRepository repository})
    : _repository = repository;

  final IWeatherRepository _repository;

  ResultFuture<void> call({
    required WeatherSource source,
    required bool auto,
    required WeatherInterval interval,
  }) =>
      _repository.saveSchedule(source: source, auto: auto, interval: interval);
}
