import 'package:injectable/injectable.dart';

import '../enums/weather_interval.dart';
import '../enums/weather_source.dart';
import '../repositories/weather_repository.dart';

@lazySingleton
class GetWeatherScheduleUseCase {
  const GetWeatherScheduleUseCase({required IWeatherRepository repository})
    : _repository = repository;

  final IWeatherRepository _repository;

  ({WeatherSource source, bool auto, WeatherInterval interval}) call() =>
      _repository.readSchedule();
}
