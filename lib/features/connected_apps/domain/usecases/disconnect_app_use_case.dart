import 'package:injectable/injectable.dart';

import '../../../../core/error/typedef.dart';
import '../entities/connected_apps_overview.dart';
import '../enums/connected_app_kind.dart';
import '../repositories/connected_apps_repository.dart';

@lazySingleton
class DisconnectAppUseCase {
  const DisconnectAppUseCase({required IConnectedAppsRepository repository})
    : _repository = repository;

  final IConnectedAppsRepository _repository;

  ResultFuture<ConnectedAppsOverview> call({required ConnectedAppKind kind}) =>
      _repository.disconnect(kind: kind);
}
