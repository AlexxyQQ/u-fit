import 'package:injectable/injectable.dart';

import '../../../../core/error/typedef.dart';
import '../entities/health_day.dart';
import '../repositories/health_repository.dart';

@lazySingleton
class SyncHealthHistoryUseCase {
  const SyncHealthHistoryUseCase({required IHealthRepository repository})
    : _repository = repository;

  final IHealthRepository _repository;

  ResultFuture<List<HealthDay>> call() => _repository.sync();
}
