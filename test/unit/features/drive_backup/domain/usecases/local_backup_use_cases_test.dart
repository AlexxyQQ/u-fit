import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/core/error/failure.dart';
import 'package:ultima_companion/features/drive_backup/domain/repositories/drive_backup_repository.dart';
import 'package:ultima_companion/features/drive_backup/domain/usecases/restore_local_backup_use_case.dart';
import 'package:ultima_companion/features/drive_backup/domain/usecases/save_local_backup_use_case.dart';

class _Repository extends Mock implements IDriveBackupRepository {}

void main() {
  late _Repository repository;

  setUp(() {
    repository = _Repository();
  });

  test('SaveLocalBackupUseCase delegates to repository', () async {
    when(
      () => repository.saveLocalBackup(),
    ).thenAnswer((_) async => const Right(null));
    final useCase = SaveLocalBackupUseCase(repository: repository);

    final result = await useCase();

    expect(result, const Right<Failure, void>(null));
    verify(() => repository.saveLocalBackup()).called(1);
  });

  test('RestoreLocalBackupUseCase delegates to repository', () async {
    when(
      () => repository.restoreLocalBackup(),
    ).thenAnswer((_) async => const Right(null));
    final useCase = RestoreLocalBackupUseCase(repository: repository);

    final result = await useCase();

    expect(result, const Right<Failure, void>(null));
    verify(() => repository.restoreLocalBackup()).called(1);
  });
}
