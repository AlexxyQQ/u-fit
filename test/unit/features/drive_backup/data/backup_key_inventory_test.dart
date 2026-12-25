import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ultima_companion/features/drive_backup/data/data_sources/local/backup_snapshot_data_source.dart';
import 'package:ultima_companion/features/drive_backup/data/helpers/backup_key_policy.dart';

void main() {
  const storageApis = [
    'IPreferencesStore',
    'SharedPreferences',
    'ISecureStore',
    'FlutterSecureStorage',
    'EncryptedHiveStore',
    'IAnalyticsStorage',
    'Hive.',
    'getApplicationSupportDirectory',
    'getApplicationDocumentsDirectory',
    'getLibraryDirectory',
    'getTemporaryDirectory',
  ];

  const classifiedFiles = {
    'features/exercise/data/repositories/workout_repository_impl.dart',
    'core/services/watch_link/data/watch_write_breaker_impl.dart',
    'core/services/analytics/data/analytics_identity_store_impl.dart',
    'core/services/analytics/data/analytics_queue_store_impl.dart',
    'core/services/analytics/data/destinations/local_analytics_destination.dart',
    'core/services/analytics/data/encrypted_hive_analytics_storage.dart',
    'core/services/analytics/domain/analytics_storage.dart',
    'core/services/watch_link/data/moyoung/moyoung_binding_store.dart',
    'core/session/secure_token_store.dart',
    'core/session/session_manager_impl.dart',
    'core/storage/encrypted_hive_store.dart',
    'core/storage/flutter_secure_store.dart',
    'core/storage/key_value_stores.dart',
    'core/storage/shared_preferences_store.dart',
    'core/storage/storage_module.dart',
    'features/app_settings/data/repositories/app_preferences_repository_impl.dart',
    'features/connected_apps/data/data_sources/local/connected_apps_preferences.dart',
    'features/health/data/repositories/health_repository_impl.dart',
    'features/permission/data/repositories/permission_skip_repository_impl.dart',
    'features/phone_events/data/data_sources/local/forwarding_settings_local_data_source_impl.dart',
    'features/watch_connection/data/data_sources/local/watch_local_data_source_impl.dart',
    'features/watch_faces/data/repositories/companion_face_slots_repository_impl.dart',
    'features/watch_settings/data/repositories/watch_settings_repository_impl.dart',
    'features/weather/data/repositories/weather_repository_impl.dart',
    'core/generic/data/json_collection_store.dart',
  };

  const notKeys = {'slot.json'};
  const retiredKeys = {'session.watch_faces.custom_drafts'};

  List<({String path, String source})> storageFiles() => [
    for (final file in Directory('lib').listSync(recursive: true))
      if (file is File &&
          file.path.endsWith('.dart') &&
          !file.path.endsWith('.g.dart') &&
          !file.path.endsWith('.config.dart') &&
          !file.path.endsWith('.freezed.dart') &&
          !file.path.startsWith('lib/features/drive_backup/'))
        if (storageApis.any(file.readAsStringSync().contains))
          (path: file.path.substring(4), source: file.readAsStringSync()),
  ];

  Iterable<String> keysIn(String source) sync* {
    final code = source
        .split('\n')
        .where(
          (line) => !RegExp(r'^\s*(import|export|part|///|//)').hasMatch(line),
        )
        .join('\n')
        .replaceAll(r'${SessionScope.keyPrefix}', 'session.');
    final dotted = RegExp(r"'([a-z_]+\.[a-z0-9_.]*)(?:\$[^']*)?'");
    final named = RegExp(r"(?:[Kk]ey|[Pp]refix|keyName)\w*\s*=\s*'([^'$]+)'");
    for (final pattern in [dotted, named]) {
      for (final match in pattern.allMatches(code)) {
        yield match.group(1)!;
      }
    }
  }

  bool classified(String key) =>
      notKeys.contains(key) ||
      BackupKeyPolicy.kindOf(key: key) != null ||
      BackupKeyPolicy.isExcluded(key: key) ||
      const ['session.', 'secure_records_v2', 'hiveKeyVault'].contains(key);

  test('every file that persists data has been reviewed for backup', () {
    expect(
      storageFiles()
          .map((file) => file.path)
          .toSet()
          .difference(classifiedFiles),
      isEmpty,
      reason:
          'A new file persists data. Classify it in BackupKeyPolicy or '
          'BackupSnapshotDataSource, then list it here.',
    );
  });

  test('every storage key is either backed up or excluded', () {
    final unclassified = {
      for (final file in storageFiles())
        for (final key in keysIn(file.source))
          if (!classified(key)) '${file.path}: $key',
    };

    expect(unclassified, isEmpty);
  });

  test('every backed up key still exists in the app', () {
    final keys = {for (final file in storageFiles()) ...keysIn(file.source)};

    expect(
      keys,
      containsAll(
        BackupKeyPolicy.included.keys.toSet().difference(retiredKeys),
      ),
    );
    expect(keys, containsAll(BackupKeyPolicy.includedPrefixes.keys));
  });

  test('saved faces are read from where the app keeps them', () {
    final repository = File(
      'lib/features/watch_faces/data/repositories/'
      'companion_face_slots_repository_impl.dart',
    ).readAsStringSync();

    expect(
      repository,
      contains('/${BackupSnapshotDataSource.faceSlotsDirectory}'),
    );
  });
}
