import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/core/error/failure.dart';
import 'package:ultima_companion/core/storage/key_value_stores.dart';
import 'package:ultima_companion/features/connected_apps/data/data_sources/local/apple_health_data_source.dart';
import 'package:ultima_companion/features/connected_apps/data/data_sources/local/connected_apps_preferences.dart';
import 'package:ultima_companion/features/connected_apps/data/data_sources/local/health_connect_data_source.dart';
import 'package:ultima_companion/features/connected_apps/data/data_sources/local/health_csv_exporter.dart';
import 'package:ultima_companion/features/connected_apps/data/data_sources/remote/strava_api_data_source.dart';
import 'package:ultima_companion/features/connected_apps/data/data_sources/remote/strava_auth_data_source.dart';
import 'package:ultima_companion/features/connected_apps/data/models/strava_credentials.dart';
import 'package:ultima_companion/features/connected_apps/data/models/strava_tokens.dart';
import 'package:ultima_companion/features/connected_apps/data/repositories/connected_apps_repository_impl.dart';
import 'package:ultima_companion/features/connected_apps/domain/enums/connected_app_kind.dart';
import 'package:ultima_companion/features/connected_apps/domain/enums/connected_app_state.dart';
import 'package:ultima_companion/features/connected_apps/domain/params/connect_app_params.dart';
import 'package:ultima_companion/features/health/domain/entities/health_day.dart';
import 'package:ultima_companion/features/health/domain/repositories/health_repository.dart';

class _InMemoryPrefs implements IPreferencesStore {
  final Map<String, Object> _store = {};

  @override
  Set<String> keys() => _store.keys.toSet();

  @override
  String? getString({required String key}) => _store[key] as String?;

  @override
  Future<void> setString({required String key, required String value}) async {
    _store[key] = value;
  }

  @override
  bool? getBool({required String key}) => _store[key] as bool?;

  @override
  Future<void> setBool({required String key, required bool value}) async {
    _store[key] = value;
  }

  @override
  Future<void> remove({required String key}) async {
    _store.remove(key);
  }

  @override
  Future<void> removeByPrefix({required String prefix}) async {
    _store.removeWhere((key, _) => key.startsWith(prefix));
  }

  @override
  Future<void> clear() async {
    _store.clear();
  }
}

class _InMemorySecureStore implements ISecureStore {
  final Map<String, String> _store = {};

  @override
  Future<String?> read({required String key}) async => _store[key];

  @override
  Future<void> write({required String key, required String value}) async {
    _store[key] = value;
  }

  @override
  Future<void> delete({required String key}) async {
    _store.remove(key);
  }

  @override
  Future<void> deleteAll() async {
    _store.clear();
  }
}

class _MockStravaAuth extends Mock implements StravaAuthDataSource {}

class _MockStravaApi extends Mock implements StravaApiDataSource {}

class _MockAppleHealth extends Mock implements AppleHealthDataSource {}

class _MockHealthConnect extends Mock implements HealthConnectDataSource {}

class _MockCsvExporter extends Mock implements HealthCsvExporter {}

class _MockHealthRepository extends Mock implements IHealthRepository {}

void main() {
  late ConnectedAppsPreferences preferences;
  late _MockStravaAuth stravaAuth;
  late _MockStravaApi stravaApi;
  late _MockAppleHealth appleHealth;
  late _MockHealthConnect healthConnect;
  late _MockCsvExporter csvExporter;
  late _MockHealthRepository healthRepository;
  late ConnectedAppsRepositoryImpl repository;

  final fixedNow = DateTime(2026, 12, 22, 10, 30);

  setUpAll(() {
    registerFallbackValue(
      const StravaCredentials(clientId: 'id', clientSecret: 'sec'),
    );
  });

  setUp(() {
    preferences = ConnectedAppsPreferences(
      preferences: _InMemoryPrefs(),
      secureStore: _InMemorySecureStore(),
    );
    stravaAuth = _MockStravaAuth();
    stravaApi = _MockStravaApi();
    appleHealth = _MockAppleHealth();
    healthConnect = _MockHealthConnect();
    csvExporter = _MockCsvExporter();
    healthRepository = _MockHealthRepository();

    when(() => stravaAuth.resolveCredentials()).thenAnswer((_) async => null);
    when(() => appleHealth.isAvailable()).thenAnswer((_) async => false);
    when(() => healthConnect.isAvailable()).thenAnswer((_) async => true);
    when(() => healthRepository.readSaved()).thenReturn([
      HealthDay(date: DateTime(2026, 12, 22), steps: 7000, calories: 280),
    ]);

    repository = ConnectedAppsRepositoryImpl(
      preferences: preferences,
      stravaAuth: stravaAuth,
      stravaApi: stravaApi,
      appleHealth: appleHealth,
      healthConnect: healthConnect,
      csvExporter: csvExporter,
      healthRepository: healthRepository,
      now: () => fixedNow,
    );
  });

  test('getOverview reports platform availability and setup state', () async {
    final result = await repository.getOverview();

    expect(result.isRight(), isTrue);
    final overview = result.getOrElse((_) => throw StateError('unexpected'));
    expect(overview.strava.state, ConnectedAppState.needsSetup);
    expect(overview.appleHealth.state, ConnectedAppState.unavailable);
    expect(overview.healthConnect.state, ConnectedAppState.disconnected);
  });

  test('connects, syncs, and disconnects Health Connect', () async {
    when(() => healthConnect.connect()).thenAnswer((_) async => true);
    when(
      () => healthConnect.sync(days: any(named: 'days')),
    ).thenAnswer((_) async => 1);
    when(() => healthConnect.disconnect()).thenAnswer((_) async {});

    final connected = await repository.connect(
      params: const ConnectAppParams(kind: ConnectedAppKind.healthConnect),
    );
    expect(
      connected.getOrElse((_) => throw StateError('fail')).healthConnect.state,
      ConnectedAppState.connected,
    );

    final synced = await repository.sync(kind: ConnectedAppKind.healthConnect);
    expect(
      synced
          .getOrElse((_) => throw StateError('fail'))
          .healthConnect
          .lastSyncedAt,
      fixedNow,
    );

    final disconnected = await repository.disconnect(
      kind: ConnectedAppKind.healthConnect,
    );
    expect(
      disconnected
          .getOrElse((_) => throw StateError('fail'))
          .healthConnect
          .state,
      ConnectedAppState.disconnected,
    );
  });

  test('returns permission failure when Apple Health denies access', () async {
    when(() => appleHealth.isAvailable()).thenAnswer((_) async => true);
    when(() => appleHealth.connect()).thenAnswer((_) async => false);

    final result = await repository.connect(
      params: const ConnectAppParams(kind: ConnectedAppKind.appleHealth),
    );

    expect(result.isLeft(), isTrue);
    result.match(
      (failure) => expect(failure.type, FailureType.permission),
      (_) => fail('expected failure'),
    );
  });

  test('connects and syncs Strava with OAuth code', () async {
    const creds = StravaCredentials(clientId: '42', clientSecret: 'sec');
    when(
      () => stravaAuth.resolveCredentials(
        clientId: any(named: 'clientId'),
        clientSecret: any(named: 'clientSecret'),
      ),
    ).thenAnswer((_) async => creds);
    when(
      () => stravaAuth.exchangeCode(code: 'auth-code', credentials: creds),
    ).thenAnswer((_) async {
      final tokens = StravaTokens(
        accessToken: 'tok',
        refreshToken: 'ref',
        expiresAt: DateTime.utc(2030),
        athleteName: 'Sam',
      );
      await preferences.saveStravaTokens(tokens: tokens);
      return tokens;
    });
    when(
      () => stravaAuth.validAccessToken(now: any(named: 'now')),
    ).thenAnswer((_) async => 'tok');
    when(
      () => stravaApi.uploadActivities(
        accessToken: 'tok',
        days: any(named: 'days'),
        alreadySyncedDayKeys: any(named: 'alreadySyncedDayKeys'),
      ),
    ).thenAnswer((_) async => {'2026-12-22'});

    final connected = await repository.connect(
      params: const ConnectAppParams(
        kind: ConnectedAppKind.strava,
        authorizationCode: 'auth-code',
      ),
    );
    final stravaStatus = connected
        .getOrElse((_) => throw StateError('fail'))
        .strava;
    expect(stravaStatus.state, ConnectedAppState.connected);
    expect(stravaStatus.accountLabel, 'Sam');

    final synced = await repository.sync(kind: ConnectedAppKind.strava);
    expect(
      synced.getOrElse((_) => throw StateError('fail')).strava.lastSyncedAt,
      fixedNow,
    );
    expect(
      preferences.syncedDayKeys(kind: ConnectedAppKind.strava),
      contains('2026-12-22'),
    );
  });

  test('exports health CSV via HealthCsvExporter', () async {
    when(
      () => csvExporter.export(
        days: any(named: 'days'),
        now: any(named: 'now'),
      ),
    ).thenAnswer((_) async => '/tmp/export.csv');

    final result = await repository.exportHealthCsv();

    expect(result.getOrElse((_) => null), '/tmp/export.csv');
  });
}
