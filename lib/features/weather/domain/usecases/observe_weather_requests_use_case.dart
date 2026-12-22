import 'package:injectable/injectable.dart';

import '../repositories/weather_repository.dart';

@lazySingleton
class ObserveWeatherRequestsUseCase {
  const ObserveWeatherRequestsUseCase({required IWeatherRepository repository})
    : _repository = repository;

  final IWeatherRepository _repository;

  Stream<void> call() => _repository.watchRequests;
}
