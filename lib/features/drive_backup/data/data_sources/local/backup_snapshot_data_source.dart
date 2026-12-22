import 'dart:io';

import 'package:injectable/injectable.dart';
import 'package:path_provider/path_provider.dart';

import '../../../../../core/error/app_exception.dart';
import '../../../../../core/storage/encrypted_hive_store.dart';
import '../../../../../core/storage/key_value_stores.dart';
import '../../enums/backup_value_kind.dart';
import '../../helpers/backup_key_policy.dart';
import '../../helpers/backup_validator.dart';
import '../../models/backup_contents.dart';

@lazySingleton
class BackupSnapshotDataSource {
  BackupSnapshotDataSource({
    required IPreferencesStore preferences,
    required EncryptedHiveStore records,
    @ignoreParam
    Future<Directory> Function() directory = getApplicationSupportDirectory,
  }) : _preferences = preferences,
       _records = records,
       _directory = directory;

  static const String faceSlotsDirectory = 'companion_face_slots';

  final IPreferencesStore _preferences;
  final EncryptedHiveStore _records;
  final Future<Directory> Function() _directory;

  Future<BackupContents> capture() => _files(() async {
    final preferences = <String, Object>{};
    for (final key in _preferences.keys()) {
      final kind = BackupKeyPolicy.kindOf(key: key);
      if (kind == null) {
        continue;
      }
      final Object? value = kind == BackupValueKind.flag
          ? _preferences.getBool(key: key)
          : _preferences.getString(key: key);
      if (value != null) {
        preferences[key] = value;
      }
    }
    final slots = <String, String>{};
    for (var slot = 1; slot <= BackupValidator.slotCount; slot++) {
      final file = await _slotFile(slot: slot);
      if (file.existsSync()) {
        slots['$slot'] = await file.readAsString();
      }
    }
    final records = <String, String>{};
    for (final key in await _records.keys()) {
      if (BackupKeyPolicy.isExcluded(key: key)) {
        continue;
      }
      final value = await _records.read(key: key);
      if (value != null) {
        records[key] = value;
      }
    }
    return BackupContents(
      preferences: preferences,
      faceSlots: slots,
      records: records,
    );
  });

  Future<void> apply({required BackupContents contents}) => _files(() async {
    for (final key in _preferences.keys().toList()) {
      if (BackupKeyPolicy.kindOf(key: key) != null &&
          !contents.preferences.containsKey(key)) {
        await _preferences.remove(key: key);
      }
    }
    for (final entry in contents.preferences.entries) {
      final value = entry.value;
      if (value is bool) {
        await _preferences.setBool(key: entry.key, value: value);
      } else {
        await _preferences.setString(key: entry.key, value: value as String);
      }
    }
    for (var slot = 1; slot <= BackupValidator.slotCount; slot++) {
      final file = await _slotFile(slot: slot);
      final value = contents.faceSlots['$slot'];
      if (value != null) {
        await file.parent.create(recursive: true);
        final temporary = File('${file.path}.restore');
        await temporary.writeAsString(value, flush: true);
        await temporary.rename(file.path);
      } else if (file.existsSync()) {
        await file.delete();
      }
    }
    for (final key in await _records.keys()) {
      if (!BackupKeyPolicy.isExcluded(key: key) &&
          !contents.records.containsKey(key)) {
        await _records.delete(key: key);
      }
    }
    for (final entry in contents.records.entries) {
      await _records.write(key: entry.key, value: entry.value);
    }
  });

  Future<File> _slotFile({required int slot}) async =>
      File('${(await _directory()).path}/$faceSlotsDirectory/$slot.json');

  Future<T> _files<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on FileSystemException catch (error) {
      throw StorageException(debugMessage: 'backup files', cause: error);
    }
  }
}
