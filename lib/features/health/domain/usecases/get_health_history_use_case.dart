import 'package:injectable/injectable.dart';

import '../entities/health_day.dart';
import '../repositories/health_repository.dart';

@lazySingleton
class GetHealthHistoryUseCase {
  const GetHealthHistoryUseCase({required IHealthRepository repository})
    : _repository = repository;

  final IHealthRepository _repository;

  List<HealthDay> call() => _repository.readSaved();
}
