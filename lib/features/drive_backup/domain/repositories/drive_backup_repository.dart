import '../../../../core/error/typedef.dart';
import '../entities/drive_backup_status.dart';
import '../enums/drive_backup_trigger.dart';

abstract interface class IDriveBackupRepository {
  DriveBackupStatus get status;

  Stream<DriveBackupStatus> watchStatus();

  ResultFuture<DriveBackupStatus> restoreConnection();

  ResultFuture<void> connect();

  ResultFuture<void> disconnect();

  ResultFuture<void> backup({required DriveBackupTrigger trigger});

  ResultFuture<void> restore();

  ResultFuture<void> saveLocalBackup();

  ResultFuture<void> restoreLocalBackup();

  ResultFuture<void> recoverInterruptedRestore();

  ResultFuture<void> setAutoBackup({required bool enabled});
}
