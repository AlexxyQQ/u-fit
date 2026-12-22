import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/core/error/failure.dart';
import 'package:ultima_companion/features/drive_backup/domain/entities/drive_backup_status.dart';
import 'package:ultima_companion/features/drive_backup/domain/enums/drive_backup_trigger.dart';
import 'package:ultima_companion/features/drive_backup/domain/usecases/backup_to_drive_use_case.dart';
import 'package:ultima_companion/features/drive_backup/domain/usecases/connect_drive_use_case.dart';
import 'package:ultima_companion/features/drive_backup/domain/usecases/disconnect_drive_use_case.dart';
import 'package:ultima_companion/features/drive_backup/domain/usecases/get_drive_connection_use_case.dart';
import 'package:ultima_companion/features/drive_backup/domain/usecases/restore_from_drive_use_case.dart';
import 'package:ultima_companion/features/drive_backup/domain/usecases/restore_local_backup_use_case.dart';
import 'package:ultima_companion/features/drive_backup/domain/usecases/save_local_backup_use_case.dart';
import 'package:ultima_companion/features/drive_backup/domain/usecases/set_drive_auto_backup_use_case.dart';
import 'package:ultima_companion/features/drive_backup/domain/usecases/watch_drive_backup_status_use_case.dart';
import 'package:ultima_companion/features/drive_backup/presentation/bloc/drive_backup_cubit.dart';
import 'package:ultima_companion/features/drive_backup/presentation/enums/drive_backup_operation.dart';
import 'package:ultima_companion/features/drive_backup/presentation/observers/drive_auto_backup_observer.dart';

class _Connection extends Mock implements GetDriveConnectionUseCase {}

class _Watch extends Mock implements WatchDriveBackupStatusUseCase {}

class _Connect extends Mock implements ConnectDriveUseCase {}

class _Disconnect extends Mock implements DisconnectDriveUseCase {}

class _Backup extends Mock implements BackupToDriveUseCase {}

class _Restore extends Mock implements RestoreFromDriveUseCase {}

class _SaveLocal extends Mock implements SaveLocalBackupUseCase {}

class _RestoreLocal extends Mock implements RestoreLocalBackupUseCase {}

class _Auto extends Mock implements SetDriveAutoBackupUseCase {}

void main() {
  const status = DriveBackupStatus(available: true, email: 'a@b.c');
  const failure = Failure(messageKey: 'offline', type: FailureType.network);

  late _Connection connection;
  late _Watch watch;
  late _Connect connect;
  late _Backup backup;
  late _Restore restore;
  late _SaveLocal saveLocal;
  late _RestoreLocal restoreLocal;
  late _Auto auto;

  setUpAll(() => registerFallbackValue(DriveBackupTrigger.manual));

  setUp(() {
    connection = _Connection();
    watch = _Watch();
    connect = _Connect();
    backup = _Backup();
    restore = _Restore();
    saveLocal = _SaveLocal();
    restoreLocal = _RestoreLocal();
    auto = _Auto();
    when(() => connection.current).thenReturn(status);
    when(() => connection()).thenAnswer((_) async => const Right(status));
    when(() => watch()).thenAnswer((_) => const Stream.empty());
    when(
      () => backup(trigger: any(named: 'trigger')),
    ).thenAnswer((_) async => const Right(null));
    when(() => saveLocal()).thenAnswer((_) async => const Right(null));
    when(() => restoreLocal()).thenAnswer((_) async => const Right(null));
  });

  DriveBackupCubit build() => DriveBackupCubit(
    connection: connection,
    watchStatus: watch,
    connect: connect,
    disconnect: _Disconnect(),
    backup: backup,
    restore: restore,
    saveLocal: saveLocal,
    restoreLocal: restoreLocal,
    setAutoBackup: auto,
  );

  blocTest<DriveBackupCubit, DriveBackupState>(
    'reports a finished manual backup',
    build: build,
    act: (cubit) => cubit.backup(),
    expect: () => const [
      DriveBackupState(
        status: status,
        operation: DriveBackupOperation.backingUp,
      ),
      DriveBackupState(status: status, saved: true),
    ],
  );

  blocTest<DriveBackupCubit, DriveBackupState>(
    'reports a finished local backup save',
    build: build,
    act: (cubit) => cubit.saveLocal(),
    expect: () => const [
      DriveBackupState(
        status: status,
        operation: DriveBackupOperation.savingLocal,
      ),
      DriveBackupState(status: status, savedLocal: true),
    ],
  );

  blocTest<DriveBackupCubit, DriveBackupState>(
    'says nothing when local backup save is cancelled',
    setUp: () => when(() => saveLocal()).thenAnswer(
      (_) async => const Left(
        Failure(messageKey: 'cancelled', type: FailureType.cancelled),
      ),
    ),
    build: build,
    act: (cubit) => cubit.saveLocal(),
    skip: 1,
    expect: () => const [DriveBackupState(status: status)],
  );

  blocTest<DriveBackupCubit, DriveBackupState>(
    'keeps the failure of a local restore',
    setUp: () =>
        when(() => restoreLocal()).thenAnswer((_) async => const Left(failure)),
    build: build,
    act: (cubit) => cubit.restoreLocal(),
    expect: () => const [
      DriveBackupState(
        status: status,
        operation: DriveBackupOperation.restoringLocal,
      ),
      DriveBackupState(status: status, failure: failure),
    ],
  );

  blocTest<DriveBackupCubit, DriveBackupState>(
    'keeps the failure of a restore',
    setUp: () =>
        when(() => restore()).thenAnswer((_) async => const Left(failure)),
    build: build,
    act: (cubit) => cubit.restore(),
    skip: 1,
    expect: () => const [DriveBackupState(status: status, failure: failure)],
  );

  blocTest<DriveBackupCubit, DriveBackupState>(
    'says nothing when the Google sheet is dismissed',
    setUp: () => when(() => connect()).thenAnswer(
      (_) async => const Left(
        Failure(messageKey: 'cancelled', type: FailureType.cancelled),
      ),
    ),
    build: build,
    act: (cubit) => cubit.connect(),
    skip: 1,
    expect: () => const [DriveBackupState(status: status)],
  );

  blocTest<DriveBackupCubit, DriveBackupState>(
    'backs up once automatic backup is turned on',
    setUp: () => when(
      () => auto(enabled: true),
    ).thenAnswer((_) async => const Right(null)),
    build: build,
    act: (cubit) => cubit.setAutoBackup(enabled: true),
    verify: (_) =>
        verify(() => backup(trigger: DriveBackupTrigger.automatic)).called(1),
  );

  test('follows status changes while idle', () async {
    final statuses = StreamController<DriveBackupStatus>();
    when(() => watch()).thenAnswer((_) => statuses.stream);
    final cubit = build();
    statuses.add(status.copyWith(restartRequired: true));
    await Future<void>.delayed(Duration.zero);

    expect(cubit.state.canAct, isFalse);
    await cubit.close();
    await statuses.close();
  });

  testWidgets('backs up a while after start and after returning', (
    tester,
  ) async {
    when(
      () => connection.current,
    ).thenReturn(status.copyWith(autoBackup: true));
    final observer = DriveAutoBackupObserver(
      connection: connection,
      backup: backup,
    )..install();
    await tester.pump(DriveAutoBackupObserver.defaultDelay);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump(DriveAutoBackupObserver.defaultDelay);
    observer.dispose();

    verify(() => backup(trigger: DriveBackupTrigger.automatic)).called(2);
  });

  testWidgets('does not back up while automatic backup is off', (tester) async {
    final observer = DriveAutoBackupObserver(
      connection: connection,
      backup: backup,
    )..install();
    await tester.pump(DriveAutoBackupObserver.defaultDelay);
    observer.dispose();

    verifyNever(() => backup(trigger: any(named: 'trigger')));
  });
}
