import 'package:injectable/injectable.dart';

import '../entities/health_day.dart';
import '../repositories/health_repository.dart';

@lazySingleton
class ObserveHealthHistoryUseCase {
  const ObserveHealthHistoryUseCase({required IHealthRepository repository})
    : _repository = repository;

  final IHealthRepository _repository;

  Stream<List<HealthDay>> call() => _repository.changes;
}
