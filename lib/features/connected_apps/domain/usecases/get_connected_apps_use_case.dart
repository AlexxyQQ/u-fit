import 'package:injectable/injectable.dart';

import '../../../../core/error/typedef.dart';
import '../entities/connected_apps_overview.dart';
import '../repositories/connected_apps_repository.dart';

@lazySingleton
class GetConnectedAppsUseCase {
  const GetConnectedAppsUseCase({required IConnectedAppsRepository repository})
    : _repository = repository;

  final IConnectedAppsRepository _repository;

  ResultFuture<ConnectedAppsOverview> call() => _repository.getOverview();
}
