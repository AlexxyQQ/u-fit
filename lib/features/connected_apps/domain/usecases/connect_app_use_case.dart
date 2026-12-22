import 'package:injectable/injectable.dart';

import '../../../../core/error/typedef.dart';
import '../entities/connected_apps_overview.dart';
import '../params/connect_app_params.dart';
import '../repositories/connected_apps_repository.dart';

@lazySingleton
class ConnectAppUseCase {
  const ConnectAppUseCase({required IConnectedAppsRepository repository})
    : _repository = repository;

  final IConnectedAppsRepository _repository;

  ResultFuture<ConnectedAppsOverview> call({
    required ConnectAppParams params,
  }) => _repository.connect(params: params);
}
