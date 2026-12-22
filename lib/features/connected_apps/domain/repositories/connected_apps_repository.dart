import '../../../../core/error/typedef.dart';
import '../entities/connected_apps_overview.dart';
import '../entities/strava_auth_request.dart';
import '../enums/connected_app_kind.dart';
import '../params/connect_app_params.dart';

abstract interface class IConnectedAppsRepository {
  ResultFuture<ConnectedAppsOverview> getOverview();

  ResultFuture<StravaAuthRequest?> prepareStravaAuth({
    String? clientId,
    String? clientSecret,
  });

  ResultFuture<ConnectedAppsOverview> connect({
    required ConnectAppParams params,
  });

  ResultFuture<ConnectedAppsOverview> disconnect({
    required ConnectedAppKind kind,
  });

  ResultFuture<ConnectedAppsOverview> sync({required ConnectedAppKind kind});

  ResultFuture<String?> exportHealthCsv();
}
