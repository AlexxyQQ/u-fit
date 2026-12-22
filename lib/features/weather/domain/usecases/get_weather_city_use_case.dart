import 'package:injectable/injectable.dart';

import '../repositories/weather_repository.dart';

@lazySingleton
class GetWeatherCityUseCase {
  const GetWeatherCityUseCase({required IWeatherRepository repository})
    : _repository = repository;

  final IWeatherRepository _repository;

  String? call() => _repository.readCity();
}
