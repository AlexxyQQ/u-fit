import 'dart:typed_data';

import 'package:injectable/injectable.dart';
import 'package:rxdart/rxdart.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/error/guard.dart';
import '../../../../core/error/typedef.dart';
import '../../../../core/generic/data/async_lock.dart';
import '../../../../core/services/logger/data/app_logger.dart';
import '../../domain/entities/drive_backup_status.dart';
import '../../domain/enums/drive_backup_trigger.dart';
import '../../domain/repositories/drive_backup_repository.dart';
import '../data_sources/local/backup_snapshot_data_source.dart';
import '../data_sources/local/drive_backup_preferences.dart';
import '../data_sources/local/local_backup_file_data_source.dart';
import '../data_sources/local/restore_journal_data_source.dart';
import '../data_sources/remote/drive_auth_data_source.dart';
import '../data_sources/remote/drive_files_data_source.dart';
import '../helpers/backup_validator.dart';
import '../helpers/drive_backup_codec.dart';
import '../helpers/drive_failure_mapper.dart';
import '../models/backup_contents.dart';
import '../models/drive_backup_file_model.dart';

@LazySingleton(as: IDriveBackupRepository)
class DriveBackupRepositoryImpl implements IDriveBackupRepository {
  DriveBackupRepositoryImpl({
    required BackupSnapshotDataSource snapshot,
    required RestoreJournalDataSource journal,
    required IDriveAuthDataSource auth,
    required DriveFilesDataSource files,
    required ILocalBackupFileDataSource localFiles,
    required DriveBackupPreferences preferences,
    @ignoreParam DateTime Function() clock = DateTime.now,
  }) : _snapshot = snapshot,
       _journal = journal,
       _auth = auth,
       _files = files,
       _localFiles = localFiles,
       _preferences = preferences,
       _clock = clock;

  static const int keep = 5;
  static const Duration autoInterval = Duration(hours: 1);
  static const String _name = 'DriveBackup';

  final BackupSnapshotDataSource _snapshot;
  final RestoreJournalDataSource _journal;
  final IDriveAuthDataSource _auth;
  final DriveFilesDataSource _files;
  final ILocalBackupFileDataSource _localFiles;
  final DriveBackupPreferences _preferences;
  final DateTime Function() _clock;
  final _lock = AsyncLock();
  bool _restartRequired = false;
  late final BehaviorSubject<DriveBackupStatus> _status =
      BehaviorSubject.seeded(_read());

  @override
  DriveBackupStatus get status => _status.value;

  @override
  Stream<DriveBackupStatus> watchStatus() => _status.stream;

  @override
  ResultFuture<DriveBackupStatus> restoreConnection() => _run(() async {
    if (_auth.isConfigured && _preferences.email != null) {
      final email = await _auth.restore();
      if (email != null) {
        await _preferences.saveEmail(email: email);
      }
    }
    return _publish();
  });

  @override
  ResultFuture<void> connect() => _run(() async {
    final email = await _auth.connect();
    if (email != _preferences.email) {
      await _preferences.clear();
    }
    await _preferences.saveEmail(email: email);
    _publish();
    try {
      final latest = await _authorized(
        interactive: true,
        action: (token) => _list(token: token),
      );
      await _preferences.saveLastBackup(
        at: latest.isEmpty ? null : latest.first.createdTime,
      );
      _publish();
    } on AppException catch (error, stackTrace) {
      AppLogger.warning(
        'Latest Drive backup time is unknown',
        error: error,
        stackTrace: stackTrace,
        name: _name,
      );
    }
  });

  @override
  ResultFuture<void> disconnect() => _run(() async {
    await _preferences.clear();
    _publish();
    await _auth.signOut();
  });

  @override
  ResultFuture<void> setAutoBackup({required bool enabled}) => _guard(() async {
    await _preferences.saveAutoBackup(enabled: enabled);
    if (!enabled) {
      await _preferences.clearAutoFailure();
    }
    _publish();
  });

  @override
  ResultFuture<void> backup({required DriveBackupTrigger trigger}) async {
    final result = await _run(() => _backup(trigger: trigger));
    if (trigger == DriveBackupTrigger.automatic) {
      await result.match(
        (failure) => _lock.synchronized(() async {
          if (!status.connected || !status.autoBackup) {
            return;
          }
          await _preferences.saveAutoFailure(
            at: _clock(),
            messageKey: failure.messageKey,
          );
          _publish();
        }),
        (_) async {},
      );
    }
    return result;
  }

  @override
  ResultFuture<void> restore() => _run(() async {
    _ensureRunning();
    _ensureConnected();
    final (file, contents) = await _authorized(
      interactive: true,
      action: (token) async {
        final files = await _list(token: token);
        if (files.isEmpty) {
          throw const NotFoundException(debugMessage: 'no backup');
        }
        final latest = files.first;
        final size = latest.bytes;
        if (size != null && size > DriveBackupCodec.maxBytes) {
          throw const ValidationException(
            statusCode: DriveFailureMapper.tooLarge,
          );
        }
        final bytes = await _files.download(token: token, id: latest.id);
        return (latest, DriveBackupCodec.decode(bytes: bytes));
      },
    );
    BackupValidator.validate(contents: contents);
    await _replace(contents: contents);
    _restartRequired = true;
    _publish();
    await _preferences.saveFingerprint(
      fingerprint: DriveBackupCodec.fingerprint(contents: contents),
    );
    await _preferences.saveLastBackup(at: file.createdTime);
    _publish();
  });

  @override
  ResultFuture<void> saveLocalBackup() => _run(() async {
    _ensureRunning();
    final contents = BackupValidator.sanitize(
      contents: await _snapshot.capture(),
    );
    final now = _clock();
    final bytes = DriveBackupCodec.encode(contents: contents, createdAt: now);
    if (bytes.length > DriveBackupCodec.maxBytes) {
      throw const ValidationException(statusCode: DriveFailureMapper.tooLarge);
    }
    final saved = await _localFiles.save(
      fileName: _localFileName(at: now),
      bytes: bytes,
      mimeType: DriveBackupCodec.contentType,
    );
    if (!saved) {
      throw const RequestCancelledException(debugMessage: 'local backup');
    }
    await _preferences.saveLastLocalBackup(at: now);
    _publish();
  });

  @override
  ResultFuture<void> restoreLocalBackup() => _run(() async {
    _ensureRunning();
    final bytes = await _localFiles.pick(maxBytes: DriveBackupCodec.maxBytes);
    if (bytes == null) {
      throw const RequestCancelledException(debugMessage: 'local restore');
    }
    if (bytes.length > DriveBackupCodec.maxBytes) {
      throw const ValidationException(statusCode: DriveFailureMapper.tooLarge);
    }
    final contents = DriveBackupCodec.decode(bytes: bytes);
    BackupValidator.validate(contents: contents);
    await _replace(contents: contents);
    _restartRequired = true;
    _publish();
    await _preferences.saveFingerprint(
      fingerprint: DriveBackupCodec.fingerprint(contents: contents),
    );
    _publish();
  });

  @override
  ResultFuture<void> recoverInterruptedRestore() => _run(() async {
    final bytes = await _journal.read();
    if (bytes == null) {
      return;
    }
    AppLogger.warning('Undoing an interrupted restore', name: _name);
    await _snapshot.apply(contents: DriveBackupCodec.decode(bytes: bytes));
    await _journal.delete();
  });

  Future<void> _replace({required BackupContents contents}) async {
    final previous = await _snapshot.capture();
    await _journal.write(bytes: _encode(contents: previous));
    try {
      await _snapshot.apply(contents: contents);
      await _journal.delete();
    } on Object catch (error, stackTrace) {
      try {
        await _snapshot.apply(contents: previous);
        await _journal.delete();
      } on Object catch (rollbackError, rollbackStackTrace) {
        AppLogger.error(
          'Restore could not be undone; it will be retried at next start',
          error: rollbackError,
          stackTrace: rollbackStackTrace,
          name: _name,
        );
        _restartRequired = true;
        _publish();
        throw const ValidationException(
          statusCode: DriveFailureMapper.rollbackPending,
        );
      }
      Error.throwWithStackTrace(error, stackTrace);
    }
  }

  Future<void> _backup({required DriveBackupTrigger trigger}) async {
    final automatic = trigger == DriveBackupTrigger.automatic;
    if (automatic && (!status.autoBackup || status.restartRequired)) {
      return;
    }
    _ensureRunning();
    _ensureConnected();
    final lastBackupAt = status.lastBackupAt;
    if (automatic &&
        !status.autoBackupFailed &&
        lastBackupAt != null &&
        _clock().difference(lastBackupAt) < autoInterval) {
      return;
    }
    final contents = BackupValidator.sanitize(
      contents: await _snapshot.capture(),
    );
    final fingerprint = DriveBackupCodec.fingerprint(contents: contents);
    if (automatic &&
        lastBackupAt != null &&
        fingerprint == _preferences.fingerprint) {
      await _preferences.clearAutoFailure();
      _publish();
      return;
    }
    final bytes = _encode(contents: contents);
    if (bytes.length > DriveBackupCodec.maxBytes) {
      throw const ValidationException(statusCode: DriveFailureMapper.tooLarge);
    }
    await _authorized(
      interactive: trigger.interactive,
      action: (token) async {
        if (automatic &&
            _preferences.fingerprint == null &&
            (await _list(token: token)).isNotEmpty) {
          throw const ValidationException(
            statusCode: DriveFailureMapper.existingBackup,
          );
        }
        await _files.upload(
          token: token,
          name: DriveBackupCodec.fileName,
          contentType: DriveBackupCodec.contentType,
          bytes: bytes,
        );
        await _prune(token: token);
      },
    );
    await _preferences.saveLastBackup(at: _clock());
    await _preferences.saveFingerprint(fingerprint: fingerprint);
    await _preferences.clearAutoFailure();
    _publish();
  }

  Uint8List _encode({required BackupContents contents}) =>
      DriveBackupCodec.encode(contents: contents, createdAt: _clock());

  String _localFileName({required DateTime at}) {
    final local = at.toLocal();
    String two(int value) => value.toString().padLeft(2, '0');
    final date = '${local.year}${two(local.month)}${two(local.day)}';
    final time = '${two(local.hour)}${two(local.minute)}${two(local.second)}';
    return 'u-fit-backup-$date-$time.json.gz';
  }

  Future<List<DriveBackupFileModel>> _list({required String token}) async {
    final files = await _files.list(
      token: token,
      name: DriveBackupCodec.fileName,
    );
    return files.toList()..sort(
      (a, b) => (b.createdTime ?? DateTime(0)).compareTo(
        a.createdTime ?? DateTime(0),
      ),
    );
  }

  Future<void> _prune({required String token}) async {
    try {
      final files = await _list(token: token);
      for (final file in files.skip(keep)) {
        await _files.delete(token: token, id: file.id);
      }
    } on AppException catch (error, stackTrace) {
      AppLogger.warning(
        'Old Drive backups were not removed',
        error: error,
        stackTrace: stackTrace,
        name: _name,
      );
    }
  }

  Future<T> _authorized<T>({
    required bool interactive,
    required Future<T> Function(String token) action,
  }) async {
    final token = await _token(interactive: interactive);
    await _syncEmail();
    try {
      return await action(token);
    } on UnauthorizedException {
      await _auth.clearToken(token: token);
      final fresh = await _token(interactive: interactive);
      return action(fresh);
    }
  }

  Future<String> _token({required bool interactive}) {
    final account = _preferences.email;
    if (account == null) {
      throw const UnauthorizedException(debugMessage: 'not connected');
    }
    return _auth.accessToken(interactive: interactive, account: account);
  }

  Future<void> _syncEmail() async {
    final email = _auth.email;
    if (email != null && email != _preferences.email) {
      await _preferences.clearHistory();
      await _preferences.saveEmail(email: email);
      _publish();
    }
  }

  void _ensureConnected() {
    if (!_auth.isConfigured) {
      throw const PermissionException(debugMessage: 'unconfigured');
    }
    if (_preferences.email == null) {
      throw const UnauthorizedException(debugMessage: 'not connected');
    }
  }

  void _ensureRunning() {
    if (_restartRequired) {
      throw const ValidationException(
        statusCode: DriveFailureMapper.restartFirst,
      );
    }
  }

  DriveBackupStatus _read() => _preferences.read(
    available: _auth.isConfigured,
    restartRequired: _restartRequired,
  );

  DriveBackupStatus _publish() {
    final next = _read();
    if (next != _status.value) {
      _status.add(next);
    }
    return next;
  }

  ResultFuture<T> _run<T>(Future<T> Function() action) =>
      _guard(() => _lock.synchronized(action));

  ResultFuture<T> _guard<T>(Future<T> Function() action) async => (await guard(
    action,
  )).mapLeft((failure) => DriveFailureMapper.map(failure: failure));
}
