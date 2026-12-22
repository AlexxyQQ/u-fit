import 'package:injectable/injectable.dart';

import '../repositories/weather_repository.dart';

@lazySingleton
class GetWeatherAttemptUseCase {
  const GetWeatherAttemptUseCase({required IWeatherRepository repository})
    : _repository = repository;

  final IWeatherRepository _repository;

  DateTime? call() => _repository.readAttempt();
}
