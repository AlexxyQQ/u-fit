import 'package:bloc_test/bloc_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/features/drive_backup/domain/entities/drive_backup_status.dart';
import 'package:ultima_companion/features/drive_backup/presentation/bloc/drive_backup_cubit.dart';

class DriveBackupCubitStub extends MockCubit<DriveBackupState>
    implements DriveBackupCubit {
  static void register(GetIt locator) {
    final cubit = DriveBackupCubitStub();
    when(
      () => cubit.state,
    ).thenReturn(const DriveBackupState(status: DriveBackupStatus()));
    locator.registerFactory<DriveBackupCubit>(() => cubit);
  }
}
