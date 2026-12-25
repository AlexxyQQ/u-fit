import '../enums/backup_value_kind.dart';

abstract final class BackupKeyPolicy {
  static const Map<String, BackupValueKind> included = {
    'prefs.locale': BackupValueKind.text,
    'prefs.seed_color': BackupValueKind.text,
    'prefs.has_onboarded': BackupValueKind.flag,
    'prefs.sound_on': BackupValueKind.flag,
    'health.days': BackupValueKind.json,
    'health.edits': BackupValueKind.json,
    'weather.city': BackupValueKind.text,
    'weather.auto': BackupValueKind.flag,
    'weather.interval': BackupValueKind.text,
    'weather.source': BackupValueKind.text,
    'phone_events.forward_notifications': BackupValueKind.flag,
    'phone_events.forward_calls': BackupValueKind.flag,
    'phone_events.hide_message_text': BackupValueKind.flag,
    'phone_events.apps': BackupValueKind.json,
    'phone_events.muted_apps': BackupValueKind.json,
    'watch_settings.profile': BackupValueKind.json,
    'watch_settings.contacts': BackupValueKind.json,
    'watch_settings.snapshot': BackupValueKind.json,
    'session.watch_faces.custom_drafts': BackupValueKind.json,
    'exercise.workouts': BackupValueKind.json,
  };

  static const Map<String, BackupValueKind> includedPrefixes = {
    'permission.skipped.': BackupValueKind.flag,
  };

  static const List<String> excludedPrefixes = [
    'auth.',
    'connected_apps.',
    'encrypted_hive_key',
    'analytics.',
    'drive_backup.',
    'watch.remembered',
    'watch.binding.',
    'watch_breaker.',
    'weather.attemptAt',
  ];

  static BackupValueKind? kindOf({required String key}) =>
      included[key] ??
      includedPrefixes.entries
          .where((entry) => key.startsWith(entry.key))
          .firstOrNull
          ?.value;

  static bool isExcluded({required String key}) =>
      excludedPrefixes.any(key.startsWith);
}
