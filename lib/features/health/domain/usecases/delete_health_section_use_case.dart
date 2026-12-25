import 'package:injectable/injectable.dart';

import '../../../../core/error/typedef.dart';
import '../entities/health_day.dart';
import '../enums/health_section.dart';
import '../repositories/health_repository.dart';

@lazySingleton
class DeleteHealthSectionUseCase {
  const DeleteHealthSectionUseCase({required IHealthRepository repository})
    : _repository = repository;

  final IHealthRepository _repository;

  ResultFuture<List<HealthDay>> call({
    required DateTime date,
    required HealthSection section,
  }) => _repository.deleteSection(date: date, section: section);
}
