import 'package:injectable/injectable.dart';

import '../../../../core/error/typedef.dart';
import '../repositories/connected_apps_repository.dart';

@lazySingleton
class ExportHealthDataUseCase {
  const ExportHealthDataUseCase({required IConnectedAppsRepository repository})
    : _repository = repository;

  final IConnectedAppsRepository _repository;

  ResultFuture<String?> call() => _repository.exportHealthCsv();
}
