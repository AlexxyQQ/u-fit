import 'package:injectable/injectable.dart';

import '../../../../core/error/typedef.dart';
import '../repositories/drive_backup_repository.dart';

@lazySingleton
class SaveLocalBackupUseCase {
  const SaveLocalBackupUseCase({required IDriveBackupRepository repository})
    : _repository = repository;

  final IDriveBackupRepository _repository;

  ResultFuture<void> call() => _repository.saveLocalBackup();
}
