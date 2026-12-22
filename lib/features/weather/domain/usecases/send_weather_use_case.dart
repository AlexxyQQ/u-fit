import 'package:injectable/injectable.dart';

import '../../../../core/error/typedef.dart';
import '../../../../core/services/watch_link/domain/entities/watch_weather.dart';
import '../repositories/weather_repository.dart';

@lazySingleton
class SendWeatherUseCase {
  const SendWeatherUseCase({required IWeatherRepository repository})
    : _repository = repository;

  final IWeatherRepository _repository;

  ResultFuture<void> call({
    required WatchWeather weather,
    required bool automatic,
  }) => _repository.sendToWatch(weather: weather, automatic: automatic);
}
