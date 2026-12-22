import 'package:injectable/injectable.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/error/guard.dart';
import '../../../../core/error/typedef.dart';
import '../../../health/domain/repositories/health_repository.dart';
import '../../domain/entities/connected_app_status.dart';
import '../../domain/entities/connected_apps_overview.dart';
import '../../domain/entities/strava_auth_request.dart';
import '../../domain/enums/connected_app_kind.dart';
import '../../domain/enums/connected_app_state.dart';
import '../../domain/params/connect_app_params.dart';
import '../../domain/repositories/connected_apps_repository.dart';
import '../data_sources/local/apple_health_data_source.dart';
import '../data_sources/local/connected_apps_preferences.dart';
import '../data_sources/local/health_connect_data_source.dart';
import '../data_sources/local/health_csv_exporter.dart';
import '../data_sources/remote/strava_api_data_source.dart';
import '../data_sources/remote/strava_auth_data_source.dart';
import '../helpers/connected_apps_failure_mapper.dart';

@LazySingleton(as: IConnectedAppsRepository)
class ConnectedAppsRepositoryImpl implements IConnectedAppsRepository {
  ConnectedAppsRepositoryImpl({
    required ConnectedAppsPreferences preferences,
    required StravaAuthDataSource stravaAuth,
    required StravaApiDataSource stravaApi,
    required AppleHealthDataSource appleHealth,
    required HealthConnectDataSource healthConnect,
    required HealthCsvExporter csvExporter,
    required IHealthRepository healthRepository,
    @ignoreParam DateTime Function()? now,
  }) : _preferences = preferences,
       _stravaAuth = stravaAuth,
       _stravaApi = stravaApi,
       _appleHealth = appleHealth,
       _healthConnect = healthConnect,
       _csvExporter = csvExporter,
       _healthRepository = healthRepository,
       _now = now ?? DateTime.now;

  final ConnectedAppsPreferences _preferences;
  final StravaAuthDataSource _stravaAuth;
  final StravaApiDataSource _stravaApi;
  final AppleHealthDataSource _appleHealth;
  final HealthConnectDataSource _healthConnect;
  final HealthCsvExporter _csvExporter;
  final IHealthRepository _healthRepository;
  final DateTime Function() _now;

  ResultFuture<T> _guarded<T>(Future<T> Function() body) async {
    final result = await guard(body);
    return result.mapLeft(
      (failure) => ConnectedAppsFailureMapper.map(failure: failure),
    );
  }

  @override
  ResultFuture<ConnectedAppsOverview> getOverview() => _guarded(_readOverview);

  @override
  ResultFuture<StravaAuthRequest?> prepareStravaAuth({
    String? clientId,
    String? clientSecret,
  }) => _guarded(
    () => _stravaAuth.buildAuthRequest(
      clientId: clientId,
      clientSecret: clientSecret,
    ),
  );

  @override
  ResultFuture<ConnectedAppsOverview> connect({
    required ConnectAppParams params,
  }) => _guarded(() async {
    switch (params.kind) {
      case ConnectedAppKind.strava:
        await _connectStrava(params: params);
      case ConnectedAppKind.appleHealth:
        final granted = await _appleHealth.connect();
        if (!granted) {
          throw const PermissionException(
            debugMessage: 'apple_health_permission_denied',
          );
        }
        await _preferences.markConnected(kind: ConnectedAppKind.appleHealth);
      case ConnectedAppKind.healthConnect:
        final granted = await _healthConnect.connect();
        if (!granted) {
          throw const PermissionException(
            debugMessage: 'health_connect_permission_denied',
          );
        }
        await _preferences.markConnected(kind: ConnectedAppKind.healthConnect);
    }
    return _readOverview();
  });

  @override
  ResultFuture<ConnectedAppsOverview> disconnect({
    required ConnectedAppKind kind,
  }) => _guarded(() async {
    switch (kind) {
      case ConnectedAppKind.strava:
        await _stravaAuth.deauthorize();
      case ConnectedAppKind.appleHealth:
        await _appleHealth.disconnect();
      case ConnectedAppKind.healthConnect:
        await _healthConnect.disconnect();
    }
    await _preferences.clearConnection(kind: kind);
    return _readOverview();
  });

  @override
  ResultFuture<ConnectedAppsOverview> sync({required ConnectedAppKind kind}) =>
      _guarded(() async {
        final days = _healthRepository.readSaved();
        switch (kind) {
          case ConnectedAppKind.strava:
            final token = await _stravaAuth.validAccessToken(
              now: _now().toUtc(),
            );
            final uploaded = await _stravaApi.uploadActivities(
              accessToken: token,
              days: days,
              alreadySyncedDayKeys: _preferences.syncedDayKeys(
                kind: ConnectedAppKind.strava,
              ),
            );
            await _preferences.markSynced(
              kind: ConnectedAppKind.strava,
              at: _now(),
              dayKeys: uploaded,
            );
          case ConnectedAppKind.appleHealth:
            await _appleHealth.sync(days: days);
            await _preferences.markSynced(
              kind: ConnectedAppKind.appleHealth,
              at: _now(),
            );
          case ConnectedAppKind.healthConnect:
            await _healthConnect.sync(days: days);
            await _preferences.markSynced(
              kind: ConnectedAppKind.healthConnect,
              at: _now(),
            );
        }
        return _readOverview();
      });

  @override
  ResultFuture<String?> exportHealthCsv() => _guarded(
    () => _csvExporter.export(days: _healthRepository.readSaved(), now: _now()),
  );

  Future<void> _connectStrava({required ConnectAppParams params}) async {
    final code = params.authorizationCode?.trim();
    if (code == null || code.isEmpty) {
      throw const RequestCancelledException(
        debugMessage: 'strava_auth_cancelled',
      );
    }
    final credentials = await _stravaAuth.resolveCredentials(
      clientId: params.clientId,
      clientSecret: params.clientSecret,
    );
    if (credentials == null) {
      throw const ValidationException(
        debugMessage: 'strava_credentials_missing',
      );
    }
    final tokens = await _stravaAuth.exchangeCode(
      code: code,
      credentials: credentials,
    );
    await _preferences.markConnected(
      kind: ConnectedAppKind.strava,
      accountLabel: tokens.athleteName,
    );
  }

  Future<ConnectedAppsOverview> _readOverview() async {
    final stravaTokens = await _preferences.readStravaTokens();
    final stravaCredentials = await _stravaAuth.resolveCredentials();
    final appleAvailable = await _appleHealth.isAvailable();
    final healthConnectAvailable = await _healthConnect.isAvailable();

    final stravaConnected =
        _preferences.isConnected(kind: ConnectedAppKind.strava) &&
        stravaTokens != null;
    final stravaState = stravaConnected
        ? ConnectedAppState.connected
        : stravaCredentials == null
        ? ConnectedAppState.needsSetup
        : ConnectedAppState.disconnected;

    final appleState = !appleAvailable
        ? ConnectedAppState.unavailable
        : _preferences.isConnected(kind: ConnectedAppKind.appleHealth)
        ? ConnectedAppState.connected
        : ConnectedAppState.disconnected;

    final healthConnectState = !healthConnectAvailable
        ? ConnectedAppState.unavailable
        : _preferences.isConnected(kind: ConnectedAppKind.healthConnect)
        ? ConnectedAppState.connected
        : ConnectedAppState.disconnected;

    return ConnectedAppsOverview(
      strava: ConnectedAppStatus(
        kind: ConnectedAppKind.strava,
        state: stravaState,
        accountLabel: stravaConnected
            ? _preferences.accountLabel(kind: ConnectedAppKind.strava)
            : null,
        lastSyncedAt: stravaConnected
            ? _preferences.lastSyncedAt(kind: ConnectedAppKind.strava)
            : null,
      ),
      appleHealth: ConnectedAppStatus(
        kind: ConnectedAppKind.appleHealth,
        state: appleState,
        lastSyncedAt: appleState == ConnectedAppState.connected
            ? _preferences.lastSyncedAt(kind: ConnectedAppKind.appleHealth)
            : null,
      ),
      healthConnect: ConnectedAppStatus(
        kind: ConnectedAppKind.healthConnect,
        state: healthConnectState,
        lastSyncedAt: healthConnectState == ConnectedAppState.connected
            ? _preferences.lastSyncedAt(kind: ConnectedAppKind.healthConnect)
            : null,
      ),
    );
  }
}
