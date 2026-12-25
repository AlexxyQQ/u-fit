import 'package:injectable/injectable.dart';

import '../../../../core/error/typedef.dart';
import '../entities/health_day.dart';
import '../repositories/health_repository.dart';

@lazySingleton
class DeleteHealthDayUseCase {
  const DeleteHealthDayUseCase({required IHealthRepository repository})
    : _repository = repository;

  final IHealthRepository _repository;

  ResultFuture<List<HealthDay>> call({required DateTime date}) =>
      _repository.deleteDay(date: date);
}
