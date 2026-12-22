import 'package:injectable/injectable.dart';

import '../../../../core/error/typedef.dart';
import '../../../../core/services/watch_link/domain/entities/watch_weather.dart';
import '../repositories/weather_repository.dart';

@lazySingleton
class FetchWeatherUseCase {
  const FetchWeatherUseCase({required IWeatherRepository repository})
    : _repository = repository;

  final IWeatherRepository _repository;

  ResultFuture<WatchWeather> call({required String city}) =>
      _repository.fetch(city: city);
}
