import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ultima_companion/core/storage/key_value_stores.dart';
import 'package:ultima_companion/features/connected_apps/data/data_sources/local/connected_apps_preferences.dart';
import 'package:ultima_companion/features/connected_apps/data/data_sources/remote/strava_api_data_source.dart';
import 'package:ultima_companion/features/connected_apps/data/data_sources/remote/strava_auth_data_source.dart';
import 'package:ultima_companion/features/connected_apps/data/models/strava_credentials.dart';
import 'package:ultima_companion/features/connected_apps/data/models/strava_tokens.dart';
import 'package:ultima_companion/features/health/domain/entities/health_day.dart';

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

typedef _StubHandler = ResponseBody Function(RequestOptions options);

class _FakeHttpAdapter implements HttpClientAdapter {
  _FakeHttpAdapter({required this.handler});

  final _StubHandler handler;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _jsonResponse(Map<String, Object?> body, {int statusCode = 200}) =>
    ResponseBody.fromString(
      jsonEncode(body),
      statusCode,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );

void main() {
  late _InMemoryPrefs prefs;
  late _InMemorySecureStore secure;
  late ConnectedAppsPreferences appPrefs;

  setUp(() {
    prefs = _InMemoryPrefs();
    secure = _InMemorySecureStore();
    appPrefs = ConnectedAppsPreferences(
      preferences: prefs,
      secureStore: secure,
    );
  });

  group('StravaAuthDataSource', () {
    test('returns null auth request when credentials are missing', () async {
      final dio = Dio(BaseOptions(baseUrl: 'https://www.strava.com'));
      final auth = StravaAuthDataSource(
        dio: dio,
        preferences: appPrefs,
        envClientId: '',
        envClientSecret: '',
      );

      expect(await auth.buildAuthRequest(), isNull);
    });

    test('builds authorize URL and persists provided credentials', () async {
      final dio = Dio(BaseOptions(baseUrl: 'https://www.strava.com'));
      final auth = StravaAuthDataSource(
        dio: dio,
        preferences: appPrefs,
        envClientId: '',
        envClientSecret: '',
      );

      final request = await auth.buildAuthRequest(
        clientId: '12345',
        clientSecret: 'secret-xyz',
      );

      expect(request, isNotNull);
      expect(request!.authorizeUrl, contains('client_id=12345'));
      expect(request.redirectUri, StravaAuthDataSource.redirectUri);
      expect(await appPrefs.readStravaCredentials(), isNotNull);
    });

    test('exchanges authorization code and stores tokens securely', () async {
      final adapter = _FakeHttpAdapter(
        handler: (_) => _jsonResponse({
          'access_token': 'acc-1',
          'refresh_token': 'ref-1',
          'expires_at': 1893456000,
          'athlete': {'firstname': 'Alex', 'lastname': 'Runner'},
        }),
      );
      final dio = Dio(BaseOptions(baseUrl: 'https://www.strava.com'))
        ..httpClientAdapter = adapter;
      final auth = StravaAuthDataSource(
        dio: dio,
        preferences: appPrefs,
        envClientId: '123',
        envClientSecret: 'sec',
      );

      final tokens = await auth.exchangeCode(
        code: 'oauth-code',
        credentials: const StravaCredentials(
          clientId: '123',
          clientSecret: 'sec',
        ),
      );

      expect(tokens.accessToken, 'acc-1');
      expect(tokens.refreshToken, 'ref-1');
      expect(tokens.athleteName, 'Alex Runner');
      final stored = await appPrefs.readStravaTokens();
      expect(stored?.accessToken, 'acc-1');
      expect(adapter.requests.single.path, StravaAuthDataSource.tokenPath);
    });

    test('rotates expired token using refresh token', () async {
      await appPrefs.saveStravaTokens(
        tokens: StravaTokens(
          accessToken: 'old-access',
          refreshToken: 'old-refresh',
          expiresAt: DateTime.utc(2025),
        ),
      );
      final adapter = _FakeHttpAdapter(
        handler: (_) => _jsonResponse({
          'access_token': 'new-access',
          'refresh_token': 'new-refresh',
          'expires_at': 1893456000,
        }),
      );
      final dio = Dio(BaseOptions(baseUrl: 'https://www.strava.com'))
        ..httpClientAdapter = adapter;
      final auth = StravaAuthDataSource(
        dio: dio,
        preferences: appPrefs,
        envClientId: '123',
        envClientSecret: 'sec',
      );

      final token = await auth.validAccessToken(now: DateTime.utc(2026));

      expect(token, 'new-access');
      final stored = await appPrefs.readStravaTokens();
      expect(stored?.refreshToken, 'new-refresh');
    });

    test('deauthorizes and clears stored tokens', () async {
      await appPrefs.saveStravaTokens(
        tokens: StravaTokens(
          accessToken: 'acc-1',
          refreshToken: 'ref-1',
          expiresAt: DateTime.utc(2030),
        ),
      );
      final adapter = _FakeHttpAdapter(handler: (_) => _jsonResponse({}));
      final dio = Dio(BaseOptions(baseUrl: 'https://www.strava.com'))
        ..httpClientAdapter = adapter;
      final auth = StravaAuthDataSource(
        dio: dio,
        preferences: appPrefs,
        envClientId: '123',
        envClientSecret: 'sec',
      );

      await auth.deauthorize();

      expect(
        adapter.requests.single.path,
        StravaAuthDataSource.deauthorizePath,
      );
      expect(await appPrefs.readStravaTokens(), isNull);
    });
  });

  group('StravaApiDataSource', () {
    test(
      'uploads unsynced active days and skips synced or empty days',
      () async {
        final adapter = _FakeHttpAdapter(
          handler: (_) => _jsonResponse({'id': 99}, statusCode: 201),
        );
        final dio = Dio(BaseOptions(baseUrl: 'https://www.strava.com'))
          ..httpClientAdapter = adapter;
        final api = StravaApiDataSource(dio: dio);

        final uploaded = await api.uploadActivities(
          accessToken: 'tok',
          days: [
            HealthDay(
              date: DateTime(2026, 12, 20),
              steps: 6500,
              distanceMeters: 4800,
              calories: 320,
              heartAverage: 112,
            ),
            HealthDay(date: DateTime(2026, 12, 19), steps: 5000),
            HealthDay(date: DateTime(2026, 12, 18)),
          ],
          alreadySyncedDayKeys: const {'2026-12-19'},
        );

        expect(uploaded, {'2026-12-20'});
        expect(adapter.requests, hasLength(1));
        expect(adapter.requests.single.headers['Authorization'], 'Bearer tok');
      },
    );
  });
}
