import 'package:injectable/injectable.dart';

import '../repositories/weather_repository.dart';

@lazySingleton
class ObserveWeatherHoldUseCase {
  const ObserveWeatherHoldUseCase({required IWeatherRepository repository})
    : _repository = repository;

  final IWeatherRepository _repository;

  Stream<bool> call() => _repository.automaticHeld;
}
