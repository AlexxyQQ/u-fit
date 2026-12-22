import 'dart:convert';
import 'dart:io';

import 'package:ultima_companion/core/storage/encrypted_hive_store.dart';
import 'package:ultima_companion/features/drive_backup/data/data_sources/local/backup_snapshot_data_source.dart';
import 'package:ultima_companion/features/drive_backup/data/data_sources/local/drive_backup_preferences.dart';
import 'package:ultima_companion/features/drive_backup/data/data_sources/local/restore_journal_data_source.dart';
import 'package:ultima_companion/features/drive_backup/data/data_sources/remote/drive_files_data_source.dart';
import 'package:ultima_companion/features/drive_backup/data/repositories/drive_backup_repository_impl.dart';

import '../../../../helpers/in_memory_preferences_store.dart';
import '../../../core/storage/encrypted_hive_store_test.dart'
    show InMemoryHiveKeyVault;
import 'fake_drive_auth.dart';
import 'fake_drive_server.dart';
import 'fake_local_backup_file_data_source.dart';

class DriveBackupDevice {
  DriveBackupDevice({required this.server})
    : directory = Directory.systemTemp.createTempSync('drive_backup_');

  final FakeDriveServer server;
  final Directory directory;
  final InMemoryPreferencesStore preferences = InMemoryPreferencesStore();
  final InMemoryHiveKeyVault vault = InMemoryHiveKeyVault();
  final FakeDriveAuth auth = FakeDriveAuth();
  final FakeLocalBackupFileDataSource localFiles =
      FakeLocalBackupFileDataSource();
  DateTime now = DateTime.utc(2026, 6, 1, 12);

  late final EncryptedHiveStore records = EncryptedHiveStore(
    keyVault: vault,
    directoryPath: directory.path,
  );
  late final BackupSnapshotDataSource snapshot = BackupSnapshotDataSource(
    preferences: preferences,
    records: records,
    directory: () async => directory,
  );
  late final RestoreJournalDataSource journal = RestoreJournalDataSource(
    directory: () async => directory,
  );
  late final DriveBackupRepositoryImpl repository = DriveBackupRepositoryImpl(
    snapshot: snapshot,
    journal: journal,
    auth: auth,
    files: DriveFilesDataSource(dio: server.dio),
    localFiles: localFiles,
    preferences: DriveBackupPreferences(preferences: preferences),
    clock: () => now,
  );

  File slot({required int number}) =>
      File('${directory.path}/companion_face_slots/$number.json');

  File get journalFile =>
      File('${directory.path}/${RestoreJournalDataSource.fileName}');

  void saveFace({required int number, required String name}) {
    slot(number: number)
      ..createSync(recursive: true)
      ..writeAsStringSync(
        jsonEncode({
          'name': name,
          'bytes': base64Encode([1, 2, 3]),
          'faceId': number,
        }),
      );
  }

  Future<void> dispose() async {
    await records.close();
    directory.deleteSync(recursive: true);
  }
}
