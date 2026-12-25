import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:ultima_companion/core/error/failure.dart';
import 'package:ultima_companion/features/drive_backup/data/helpers/drive_backup_codec.dart';
import 'package:ultima_companion/features/drive_backup/data/helpers/drive_failure_mapper.dart';
import 'package:ultima_companion/features/drive_backup/data/models/backup_contents.dart';
import 'package:ultima_companion/features/drive_backup/domain/enums/drive_backup_trigger.dart';

import '../helpers/drive_backup_device.dart';
import '../helpers/fake_drive_server.dart';

void main() {
  late FakeDriveServer server;
  late DriveBackupDevice phone;

  setUp(() {
    server = FakeDriveServer();
    phone = DriveBackupDevice(server: server);
  });

  tearDown(() => phone.dispose());

  Future<void> fill({required DriveBackupDevice device}) async {
    device.preferences.values.addAll({
      'prefs.seed_color': '123',
      'prefs.sound_on': false,
      'health.days': '[{"date":"2026-06-01T00:00:00.000","steps":10}]',
      'health.edits': '{"sections":{},"deleted":["2026-05-31"]}',
      'watch_settings.snapshot': '{"items":{"units":[1]},"alarms":null}',
      'permission.skipped.camera': true,
      'session.watch_faces.custom_drafts': '[]',
      'watch.remembered': '{"id":"AA:BB","name":"watch"}',
    });
    device.saveFace(number: 2, name: 'Mine');
    await device.records.write(key: 'note.1', value: 'private note');
    await device.records.write(key: 'analytics.identity', value: 'who');
  }

  Future<BackupContents> uploaded() async =>
      DriveBackupCodec.decode(bytes: server.files.values.last.bytes);

  Future<void> backUp({required DriveBackupDevice device}) async {
    await device.repository.connect();
    final result = await device.repository.backup(
      trigger: DriveBackupTrigger.manual,
    );
    expect(result.isRight(), isTrue);
  }

  Failure failureOf(Either<Failure, Object?> result) =>
      result.getLeft().toNullable()!;

  group('back up', () {
    test('uploads user data and leaves identity and pairing behind', () async {
      await fill(device: phone);
      phone.preferences.values['auth.token_pair'] = 'secret';
      await backUp(device: phone);

      final contents = await uploaded();
      expect(
        contents.preferences.keys,
        unorderedEquals([
          'prefs.seed_color',
          'prefs.sound_on',
          'health.days',
          'health.edits',
          'watch_settings.snapshot',
          'permission.skipped.camera',
          'session.watch_faces.custom_drafts',
        ]),
      );
      expect(contents.faceSlots.keys, ['2']);
      expect(contents.records, {'note.1': 'private note'});
      final text = jsonEncode(contents.toJson());
      for (final secret in ['AA:BB', 'secret', 'wearer@example.com', 'who']) {
        expect(text, isNot(contains(secret)));
      }
    });

    test('leaves a damaged face out so the backup stays usable', () async {
      phone.slot(number: 3)
        ..createSync(recursive: true)
        ..writeAsStringSync('{broken');
      await backUp(device: phone);

      expect((await uploaded()).faceSlots, isEmpty);
    });

    test('keeps only the five newest backups', () async {
      await phone.repository.connect();
      for (var i = 0; i < 7; i++) {
        await phone.repository.backup(trigger: DriveBackupTrigger.manual);
      }

      expect(server.files, hasLength(5));
    });

    test('retries once with a fresh token after a 401', () async {
      await phone.repository.connect();
      server.rejectedTokens.add('token1');
      final result = await phone.repository.backup(
        trigger: DriveBackupTrigger.manual,
      );

      expect(result.isRight(), isTrue);
      expect(phone.auth.cleared, ['token1']);
    });

    test('reports being offline', () async {
      await phone.repository.connect();
      server.offline = true;
      final result = await phone.repository.backup(
        trigger: DriveBackupTrigger.manual,
      );

      expect(failureOf(result).type, FailureType.network);
    });

    test('automatic runs only when on, changed and an hour apart', () async {
      await fill(device: phone);
      await phone.repository.connect();
      Future<void> auto() =>
          phone.repository.backup(trigger: DriveBackupTrigger.automatic);

      await auto();
      expect(server.files, isEmpty);

      await phone.repository.setAutoBackup(enabled: true);
      await auto();
      expect(server.files, hasLength(1));
      expect(phone.auth.interactiveRequests.last, isFalse);

      phone.preferences.values['prefs.seed_color'] = '456';
      await auto();
      expect(server.files, hasLength(1));

      phone.now = phone.now.add(const Duration(hours: 2));
      await auto();
      expect(server.files, hasLength(2));

      phone.now = phone.now.add(const Duration(hours: 2));
      await auto();
      expect(server.files, hasLength(2));
    });

    test('automatic never covers a backup this phone has not seen', () async {
      await fill(device: phone);
      await backUp(device: phone);
      final fresh = DriveBackupDevice(server: server);
      addTearDown(fresh.dispose);
      await fresh.repository.connect();
      await fresh.repository.setAutoBackup(enabled: true);
      fresh.now = fresh.now.add(const Duration(days: 1));

      final blocked = await fresh.repository.backup(
        trigger: DriveBackupTrigger.automatic,
      );
      expect(failureOf(blocked).statusCode, DriveFailureMapper.existingBackup);
      expect(server.files, hasLength(1));
      expect(fresh.repository.status.autoBackupFailed, isTrue);

      await fresh.repository.backup(trigger: DriveBackupTrigger.manual);
      expect(server.files, hasLength(2));
      fresh.preferences.values['prefs.seed_color'] = '7';
      fresh.now = fresh.now.add(const Duration(hours: 2));
      await fresh.repository.backup(trigger: DriveBackupTrigger.automatic);
      expect(server.files, hasLength(3));
    });

    test('records an automatic failure for the card', () async {
      await phone.repository.connect();
      await phone.repository.setAutoBackup(enabled: true);
      server.offline = true;
      await phone.repository.backup(trigger: DriveBackupTrigger.automatic);

      expect(phone.repository.status.autoBackupFailed, isTrue);
    });
  });

  group('restore', () {
    late DriveBackupDevice other;

    setUp(() async {
      other = DriveBackupDevice(server: server);
      await fill(device: phone);
      await backUp(device: phone);
      other.preferences.values.addAll({
        'prefs.seed_color': '999',
        'weather.city': 'Pokhara',
        'watch.remembered': '{"id":"CC:DD","name":"mine"}',
      });
      other.saveFace(number: 5, name: 'Local');
      await other.records.write(key: 'analytics.identity', value: 'local');
      await other.repository.connect();
    });

    tearDown(() => other.dispose());

    Future<Map<String, Object>> localData() async {
      final contents = await other.snapshot.capture();
      return {
        ...contents.preferences,
        ...contents.faceSlots,
        ...contents.records,
      };
    }

    test('replaces user data and keeps device data', () async {
      final result = await other.repository.restore();

      expect(result.isRight(), isTrue);
      expect(other.preferences.values['prefs.seed_color'], '123');
      expect(other.preferences.values['prefs.sound_on'], false);
      expect(other.preferences.values['health.edits'], contains('2026-05-31'));
      expect(other.preferences.values, isNot(contains('weather.city')));
      expect(other.preferences.values['watch.remembered'], contains('CC:DD'));
      expect(other.slot(number: 2).existsSync(), isTrue);
      expect(other.slot(number: 5).existsSync(), isFalse);
      expect(await other.records.read(key: 'analytics.identity'), 'local');
      expect(other.journalFile.existsSync(), isFalse);
      expect(other.repository.status.restartRequired, isTrue);
    });

    test('still asks for a restart if noting the time fails', () async {
      other.preferences.failOn = 'drive_backup.fingerprint';
      final result = await other.repository.restore();

      expect(result.isLeft(), isTrue);
      expect(other.preferences.values['prefs.seed_color'], '123');
      expect(other.repository.status.restartRequired, isTrue);
    });

    test('re-encrypts records with the key of the target phone', () async {
      await other.repository.restore();

      expect(await other.records.read(key: 'note.1'), 'private note');
      expect(other.vault.value, isNot(phone.vault.value));
    });

    test('asks for a restart before doing anything else', () async {
      await other.repository.restore();
      final again = await other.repository.restore();
      final upload = await other.repository.backup(
        trigger: DriveBackupTrigger.manual,
      );

      expect(failureOf(again).statusCode, DriveFailureMapper.restartFirst);
      expect(failureOf(upload).statusCode, DriveFailureMapper.restartFirst);
    });

    Future<Failure> restoreBytes(List<int> bytes) async {
      server.files.clear();
      server.add(
        bytes: Uint8List.fromList(bytes),
        created: DateTime.utc(2026, 7),
      );
      final before = await localData();
      final result = await other.repository.restore();
      expect(await localData(), before);
      expect(other.repository.status.restartRequired, isFalse);
      return failureOf(result);
    }

    test('leaves data alone when the backup is damaged', () async {
      final good = server.files.values.last.bytes;

      expect(
        (await restoreBytes(good.sublist(0, good.length ~/ 2))).type,
        FailureType.parse,
      );
      expect(
        (await restoreBytes(utf8.encode('not a backup'))).type,
        FailureType.parse,
      );
    });

    test('leaves data alone when the backup is from a newer app', () async {
      final json =
          jsonDecode(utf8.decode(gzip.decode(server.files.values.last.bytes)))
              as Map<String, dynamic>;
      json['version'] = DriveBackupCodec.version + 1;
      final failure = await restoreBytes(
        gzip.encode(utf8.encode(jsonEncode(json))),
      );

      expect(failure.statusCode, DriveFailureMapper.incompatible);
    });

    test('leaves data alone when the backup has an unknown key', () async {
      final failure = await restoreBytes(
        DriveBackupCodec.encode(
          contents: const BackupContents(
            preferences: {'auth.token_pair': 'planted'},
            faceSlots: {},
            records: {},
          ),
          createdAt: DateTime.utc(2026),
        ),
      );

      expect(failure.statusCode, DriveFailureMapper.incompatible);
      expect(other.preferences.values, isNot(contains('auth.token_pair')));
    });

    test('leaves data alone when one value is invalid', () async {
      final failure = await restoreBytes(
        DriveBackupCodec.encode(
          contents: const BackupContents(
            preferences: {'prefs.seed_color': '1'},
            faceSlots: {'9': '{}'},
            records: {},
          ),
          createdAt: DateTime.utc(2026),
        ),
      );

      expect(failure.type, FailureType.parse);
    });

    test('rolls everything back when a write fails part way', () async {
      final before = await localData();
      other.preferences.failOn = 'health.days';
      final result = await other.repository.restore();

      expect(result.isLeft(), isTrue);
      expect(await localData(), before);
      expect(other.journalFile.existsSync(), isFalse);
      expect(other.repository.status.restartRequired, isFalse);
    });

    test('finishes undoing at next start when the undo failed too', () async {
      final before = await localData();
      other.preferences.failOn = 'prefs.seed_color';
      final result = await other.repository.restore();

      expect(failureOf(result).statusCode, DriveFailureMapper.rollbackPending);
      expect(other.journalFile.existsSync(), isTrue);

      other.preferences.failOn = null;
      await other.repository.recoverInterruptedRestore();

      expect(await localData(), before);
      expect(other.journalFile.existsSync(), isFalse);
    });

    test('says so when there is nothing to restore', () async {
      server.files.clear();
      final result = await other.repository.restore();

      expect(failureOf(result).type, FailureType.notFound);
    });
  });

  test('disconnect forgets the account and keeps Drive files', () async {
    await backUp(device: phone);
    await phone.repository.disconnect();

    expect(phone.repository.status.connected, isFalse);
    expect(phone.auth.signOuts, 1);
    expect(server.files, hasLength(1));
  });

  group('local backup', () {
    test(
      'saves snapshot locally without Google Drive and records timestamp',
      () async {
        await fill(device: phone);
        final result = await phone.repository.saveLocalBackup();

        expect(result.isRight(), isTrue);
        expect(phone.localFiles.savedBytes, isNotNull);
        expect(
          phone.localFiles.savedFileName,
          matches(RegExp(r'^u-fit-backup-\d{8}-\d{6}\.json\.gz$')),
        );
        expect(phone.localFiles.savedMimeType, DriveBackupCodec.contentType);
        expect(phone.repository.status.lastLocalBackupAt, phone.now.toLocal());
        final contents = DriveBackupCodec.decode(
          bytes: phone.localFiles.savedBytes!,
        );
        expect(contents.preferences['prefs.seed_color'], '123');
        expect(contents.faceSlots.keys, ['2']);
        expect(contents.records, {'note.1': 'private note'});
      },
    );

    test('returns cancelled when local save dialog is dismissed', () async {
      phone.localFiles.cancelSave = true;
      final result = await phone.repository.saveLocalBackup();

      expect(failureOf(result).type, FailureType.cancelled);
      expect(phone.repository.status.lastLocalBackupAt, isNull);
    });

    test(
      'preserves lastLocalBackupAt when disconnecting Google Drive',
      () async {
        await backUp(device: phone);
        await phone.repository.saveLocalBackup();
        await phone.repository.disconnect();

        expect(phone.repository.status.connected, isFalse);
        expect(phone.repository.status.lastLocalBackupAt, phone.now.toLocal());
      },
    );

    test('restores from a local file without Google Drive', () async {
      await fill(device: phone);
      final saved = await phone.repository.saveLocalBackup();
      expect(saved.isRight(), isTrue);

      final other = DriveBackupDevice(server: server);
      addTearDown(other.dispose);
      other.preferences.values.addAll({
        'prefs.seed_color': '999',
        'weather.city': 'Pokhara',
        'watch.remembered': '{"id":"CC:DD","name":"mine"}',
      });
      other.saveFace(number: 5, name: 'Local');
      await other.records.write(key: 'analytics.identity', value: 'local');
      other.localFiles.nextPickBytes = phone.localFiles.savedBytes;

      final result = await other.repository.restoreLocalBackup();

      expect(result.isRight(), isTrue);
      expect(other.preferences.values['prefs.seed_color'], '123');
      expect(other.preferences.values['prefs.sound_on'], false);
      expect(other.preferences.values, isNot(contains('weather.city')));
      expect(other.preferences.values['watch.remembered'], contains('CC:DD'));
      expect(other.slot(number: 2).existsSync(), isTrue);
      expect(other.slot(number: 5).existsSync(), isFalse);
      expect(await other.records.read(key: 'note.1'), 'private note');
      expect(await other.records.read(key: 'analytics.identity'), 'local');
      expect(other.journalFile.existsSync(), isFalse);
      expect(other.repository.status.restartRequired, isTrue);
    });

    test('returns cancelled when local restore picker is dismissed', () async {
      phone.localFiles.cancelPick = true;
      final result = await phone.repository.restoreLocalBackup();

      expect(failureOf(result).type, FailureType.cancelled);
      expect(phone.repository.status.restartRequired, isFalse);
    });

    test('rejects damaged local backup file without changing data', () async {
      await fill(device: phone);
      phone.localFiles.nextPickBytes = Uint8List.fromList(
        utf8.encode('not a backup'),
      );
      final result = await phone.repository.restoreLocalBackup();

      expect(failureOf(result).type, FailureType.parse);
      expect(phone.preferences.values['prefs.seed_color'], '123');
      expect(phone.repository.status.restartRequired, isFalse);
    });

    test('rolls back local restore when a write fails part way', () async {
      await fill(device: phone);
      await phone.repository.saveLocalBackup();

      final other = DriveBackupDevice(server: server);
      addTearDown(other.dispose);
      other.preferences.values['prefs.seed_color'] = '999';
      other.preferences.failOn = 'health.days';
      other.localFiles.nextPickBytes = phone.localFiles.savedBytes;

      final result = await other.repository.restoreLocalBackup();

      expect(result.isLeft(), isTrue);
      expect(other.preferences.values['prefs.seed_color'], '999');
      expect(other.journalFile.existsSync(), isFalse);
      expect(other.repository.status.restartRequired, isFalse);
    });

    test(
      'blocks local save and restore after a restore requires restart',
      () async {
        await fill(device: phone);
        await phone.repository.saveLocalBackup();
        phone.localFiles.nextPickBytes = phone.localFiles.savedBytes;
        await phone.repository.restoreLocalBackup();

        final saveAgain = await phone.repository.saveLocalBackup();
        final restoreAgain = await phone.repository.restoreLocalBackup();

        expect(
          failureOf(saveAgain).statusCode,
          DriveFailureMapper.restartFirst,
        );
        expect(
          failureOf(restoreAgain).statusCode,
          DriveFailureMapper.restartFirst,
        );
      },
    );
  });
}
