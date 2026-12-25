import 'package:injectable/injectable.dart';

import '../../../../core/error/typedef.dart';
import '../entities/health_day.dart';
import '../enums/health_section.dart';
import '../repositories/health_repository.dart';

@lazySingleton
class EditHealthSectionUseCase {
  const EditHealthSectionUseCase({required IHealthRepository repository})
    : _repository = repository;

  final IHealthRepository _repository;

  ResultFuture<List<HealthDay>> call({
    required HealthDay day,
    required HealthSection section,
  }) => _repository.editSection(day: day, section: section);
}
