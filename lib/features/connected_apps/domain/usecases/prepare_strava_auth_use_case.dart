import 'package:injectable/injectable.dart';

import '../../../../core/error/typedef.dart';
import '../entities/strava_auth_request.dart';
import '../repositories/connected_apps_repository.dart';

@lazySingleton
class PrepareStravaAuthUseCase {
  const PrepareStravaAuthUseCase({required IConnectedAppsRepository repository})
    : _repository = repository;

  final IConnectedAppsRepository _repository;

  ResultFuture<StravaAuthRequest?> call({
    String? clientId,
    String? clientSecret,
  }) => _repository.prepareStravaAuth(
    clientId: clientId,
    clientSecret: clientSecret,
  );
}
