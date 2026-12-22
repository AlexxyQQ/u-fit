import 'package:injectable/injectable.dart';

import '../../../../core/error/typedef.dart';
import '../../../../core/services/watch_link/domain/entities/watch_weather.dart';
import '../repositories/weather_repository.dart';

@lazySingleton
class FetchLocalWeatherUseCase {
  const FetchLocalWeatherUseCase({required IWeatherRepository repository})
    : _repository = repository;

  final IWeatherRepository _repository;

  ResultFuture<WatchWeather> call() => _repository.fetchHere();
}
