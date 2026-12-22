import 'package:injectable/injectable.dart';

import '../../../../../core/storage/key_value_stores.dart';
import '../../../domain/entities/drive_backup_status.dart';

@lazySingleton
class DriveBackupPreferences {
  const DriveBackupPreferences({required IPreferencesStore preferences})
    : _preferences = preferences;

  static const String prefix = 'drive_backup.';
  static const String emailKey = 'drive_backup.email';
  static const String lastBackupKey = 'drive_backup.last_backup_at';
  static const String lastLocalBackupKey = 'drive_backup.last_local_backup_at';
  static const String autoBackupKey = 'drive_backup.auto';
  static const String autoFailedAtKey = 'drive_backup.auto_failed_at';
  static const String autoFailureKey = 'drive_backup.auto_failure';
  static const String fingerprintKey = 'drive_backup.fingerprint';

  final IPreferencesStore _preferences;

  String? get email => _preferences.getString(key: emailKey);

  String? get fingerprint => _preferences.getString(key: fingerprintKey);

  DriveBackupStatus read({
    required bool available,
    required bool restartRequired,
  }) => DriveBackupStatus(
    available: available,
    email: email,
    lastBackupAt: _date(key: lastBackupKey),
    lastLocalBackupAt: _date(key: lastLocalBackupKey),
    autoBackup: _preferences.getBool(key: autoBackupKey) ?? false,
    autoBackupFailedAt: _date(key: autoFailedAtKey),
    autoBackupFailureKey: _preferences.getString(key: autoFailureKey),
    restartRequired: restartRequired,
  );

  Future<void> saveEmail({required String email}) =>
      _preferences.setString(key: emailKey, value: email);

  Future<void> saveAutoBackup({required bool enabled}) =>
      _preferences.setBool(key: autoBackupKey, value: enabled);

  Future<void> saveLastBackup({required DateTime? at}) => at == null
      ? _preferences.remove(key: lastBackupKey)
      : _preferences.setString(
          key: lastBackupKey,
          value: at.toUtc().toIso8601String(),
        );

  Future<void> saveLastLocalBackup({required DateTime? at}) => at == null
      ? _preferences.remove(key: lastLocalBackupKey)
      : _preferences.setString(
          key: lastLocalBackupKey,
          value: at.toUtc().toIso8601String(),
        );

  Future<void> saveFingerprint({required String fingerprint}) =>
      _preferences.setString(key: fingerprintKey, value: fingerprint);

  Future<void> saveAutoFailure({
    required DateTime at,
    required String messageKey,
  }) async {
    await _preferences.setString(
      key: autoFailedAtKey,
      value: at.toUtc().toIso8601String(),
    );
    await _preferences.setString(key: autoFailureKey, value: messageKey);
  }

  Future<void> clearAutoFailure() async {
    await _preferences.remove(key: autoFailedAtKey);
    await _preferences.remove(key: autoFailureKey);
  }

  Future<void> clearHistory() async {
    await _preferences.remove(key: lastBackupKey);
    await _preferences.remove(key: fingerprintKey);
    await clearAutoFailure();
  }

  Future<void> clear() async {
    await _preferences.remove(key: emailKey);
    await _preferences.remove(key: autoBackupKey);
    await clearHistory();
  }

  DateTime? _date({required String key}) {
    final value = _preferences.getString(key: key);
    return value == null ? null : DateTime.tryParse(value)?.toLocal();
  }
}
