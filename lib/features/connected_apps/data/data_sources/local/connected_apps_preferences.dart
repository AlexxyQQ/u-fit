import 'package:injectable/injectable.dart';

import '../../../../../core/storage/key_value_stores.dart';
import '../../../domain/enums/connected_app_kind.dart';
import '../../models/strava_credentials.dart';
import '../../models/strava_tokens.dart';

@lazySingleton
class ConnectedAppsPreferences {
  const ConnectedAppsPreferences({
    required IPreferencesStore preferences,
    required ISecureStore secureStore,
  }) : _preferences = preferences,
       _secureStore = secureStore;

  static const String prefix = 'connected_apps.';
  static const String _stravaAccessTokenKey =
      'connected_apps.strava.access_token';
  static const String _stravaRefreshTokenKey =
      'connected_apps.strava.refresh_token';
  static const String _stravaExpiresAtKey = 'connected_apps.strava.expires_at';
  static const String _stravaClientIdKey = 'connected_apps.strava.client_id';
  static const String _stravaClientSecretKey =
      'connected_apps.strava.client_secret';

  final IPreferencesStore _preferences;
  final ISecureStore _secureStore;

  bool isConnected({required ConnectedAppKind kind}) =>
      _preferences.getBool(key: _connectedKey(kind: kind)) ?? false;

  String? accountLabel({required ConnectedAppKind kind}) =>
      _preferences.getString(key: _accountKey(kind: kind));

  DateTime? lastSyncedAt({required ConnectedAppKind kind}) {
    final raw = _preferences.getString(key: _lastSyncedKey(kind: kind));
    return raw == null ? null : DateTime.tryParse(raw)?.toLocal();
  }

  Set<String> syncedDayKeys({required ConnectedAppKind kind}) {
    final raw = _preferences.getString(key: _syncedDaysKey(kind: kind));
    if (raw == null || raw.isEmpty) {
      return const {};
    }
    return raw
        .split(',')
        .map((entry) => entry.trim())
        .where((entry) => entry.isNotEmpty)
        .toSet();
  }

  Future<void> markConnected({
    required ConnectedAppKind kind,
    String? accountLabel,
  }) async {
    await _preferences.setBool(key: _connectedKey(kind: kind), value: true);
    if (accountLabel != null && accountLabel.trim().isNotEmpty) {
      await _preferences.setString(
        key: _accountKey(kind: kind),
        value: accountLabel.trim(),
      );
    }
  }

  Future<void> markSynced({
    required ConnectedAppKind kind,
    required DateTime at,
    Set<String>? dayKeys,
  }) async {
    await _preferences.setString(
      key: _lastSyncedKey(kind: kind),
      value: at.toUtc().toIso8601String(),
    );
    if (dayKeys != null && dayKeys.isNotEmpty) {
      final merged = {...syncedDayKeys(kind: kind), ...dayKeys};
      await _preferences.setString(
        key: _syncedDaysKey(kind: kind),
        value: merged.join(','),
      );
    }
  }

  Future<void> clearConnection({required ConnectedAppKind kind}) async {
    await _preferences.remove(key: _connectedKey(kind: kind));
    await _preferences.remove(key: _accountKey(kind: kind));
    await _preferences.remove(key: _lastSyncedKey(kind: kind));
    await _preferences.remove(key: _syncedDaysKey(kind: kind));
  }

  Future<StravaTokens?> readStravaTokens() async {
    final accessToken = await _secureStore.read(key: _stravaAccessTokenKey);
    final refreshToken = await _secureStore.read(key: _stravaRefreshTokenKey);
    final expiresAtRaw = await _secureStore.read(key: _stravaExpiresAtKey);
    if (accessToken == null ||
        accessToken.isEmpty ||
        refreshToken == null ||
        refreshToken.isEmpty ||
        expiresAtRaw == null) {
      return null;
    }
    final epochSeconds = int.tryParse(expiresAtRaw);
    if (epochSeconds == null) {
      return null;
    }
    return StravaTokens(
      accessToken: accessToken,
      refreshToken: refreshToken,
      expiresAt: DateTime.fromMillisecondsSinceEpoch(
        epochSeconds * 1000,
        isUtc: true,
      ),
      athleteName: accountLabel(kind: ConnectedAppKind.strava),
    );
  }

  Future<void> saveStravaTokens({required StravaTokens tokens}) async {
    await _secureStore.write(
      key: _stravaAccessTokenKey,
      value: tokens.accessToken,
    );
    await _secureStore.write(
      key: _stravaRefreshTokenKey,
      value: tokens.refreshToken,
    );
    final epochSeconds =
        tokens.expiresAt.toUtc().millisecondsSinceEpoch ~/ 1000;
    await _secureStore.write(key: _stravaExpiresAtKey, value: '$epochSeconds');
  }

  Future<void> clearStravaTokens() async {
    await _secureStore.delete(key: _stravaAccessTokenKey);
    await _secureStore.delete(key: _stravaRefreshTokenKey);
    await _secureStore.delete(key: _stravaExpiresAtKey);
  }

  Future<StravaCredentials?> readStravaCredentials() async {
    final clientId = await _secureStore.read(key: _stravaClientIdKey);
    final clientSecret = await _secureStore.read(key: _stravaClientSecretKey);
    if (clientId == null || clientSecret == null) {
      return null;
    }
    final credentials = StravaCredentials(
      clientId: clientId,
      clientSecret: clientSecret,
    );
    return credentials.isValid ? credentials : null;
  }

  Future<void> saveStravaCredentials({
    required StravaCredentials credentials,
  }) async {
    await _secureStore.write(
      key: _stravaClientIdKey,
      value: credentials.clientId.trim(),
    );
    await _secureStore.write(
      key: _stravaClientSecretKey,
      value: credentials.clientSecret.trim(),
    );
  }

  String _connectedKey({required ConnectedAppKind kind}) =>
      '$prefix${kind.name}.connected';

  String _accountKey({required ConnectedAppKind kind}) =>
      '$prefix${kind.name}.account';

  String _lastSyncedKey({required ConnectedAppKind kind}) =>
      '$prefix${kind.name}.last_synced_at';

  String _syncedDaysKey({required ConnectedAppKind kind}) =>
      '$prefix${kind.name}.synced_days';
}
