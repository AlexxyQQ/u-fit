import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/app/theme/app_theme.dart';
import 'package:ultima_companion/features/drive_backup/domain/entities/drive_backup_status.dart';
import 'package:ultima_companion/features/drive_backup/presentation/bloc/drive_backup_cubit.dart';
import 'package:ultima_companion/features/home/presentation/views/widgets/settings/sections/backup_section.dart';

import '../../helpers/test_app.dart';

class _Cubit extends MockCubit<DriveBackupState> implements DriveBackupCubit {}

void main() {
  setUpAll(loadTestTranslations);

  const connected = DriveBackupStatus(
    available: true,
    email: 'wearer@example.com',
  );

  late _Cubit cubit;

  setUp(() {
    cubit = _Cubit();
    when(cubit.backup).thenAnswer((_) async {});
    when(cubit.restore).thenAnswer((_) async {});
    when(cubit.saveLocal).thenAnswer((_) async {});
    when(cubit.restoreLocal).thenAnswer((_) async {});
  });

  Future<void> pump(
    WidgetTester tester, {
    required DriveBackupStatus status,
    Stream<DriveBackupState>? changes,
  }) async {
    whenListen(
      cubit,
      changes ?? const Stream<DriveBackupState>.empty(),
      initialState: DriveBackupState(status: status),
    );
    await tester.pumpWidget(
      RepositoryProvider<GetIt>.value(
        value: GetIt.asNewInstance()
          ..registerFactory<DriveBackupCubit>(() => cubit),
        child: MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(
            body: SingleChildScrollView(child: BackupSettingsSection()),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('settings_group_backup')));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String id) async {
    await tester.ensureVisible(find.byKey(Key(id)));
    await tester.tap(find.byKey(Key(id)));
    await tester.pumpAndSettle();
  }

  testWidgets('says when the build has no Google client', (tester) async {
    await pump(tester, status: const DriveBackupStatus());

    expect(
      find.text('Google Drive backup is not set up in this build.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('drive_backup_connect')), findsNothing);
    expect(find.byKey(const Key('drive_backup_upload')), findsNothing);
    expect(find.byKey(const Key('local_backup_save')), findsOneWidget);
    expect(find.byKey(const Key('local_backup_restore')), findsOneWidget);
  });

  testWidgets('saves a local backup when asked even without Google Drive', (
    tester,
  ) async {
    await pump(tester, status: const DriveBackupStatus());
    await tap(tester, 'local_backup_save');

    verify(cubit.saveLocal).called(1);
  });

  testWidgets('restores a local backup only after confirmation', (
    tester,
  ) async {
    await pump(tester, status: const DriveBackupStatus());
    await tap(tester, 'local_backup_restore');
    await tap(tester, 'local_backup_restore_cancel');
    verifyNever(cubit.restoreLocal);

    await tap(tester, 'local_backup_restore');
    await tap(tester, 'local_backup_restore_confirm');
    verify(cubit.restoreLocal).called(1);
  });

  testWidgets('offers to connect', (tester) async {
    await pump(tester, status: const DriveBackupStatus(available: true));

    expect(find.byKey(const Key('drive_backup_connect')), findsOneWidget);
  });

  testWidgets('backs up when asked', (tester) async {
    await pump(tester, status: connected);
    await tap(tester, 'drive_backup_upload');

    verify(cubit.backup).called(1);
  });

  testWidgets('restores only after confirmation', (tester) async {
    await pump(tester, status: connected);
    await tap(tester, 'drive_backup_restore');
    await tap(tester, 'drive_backup_restore_cancel');
    verifyNever(cubit.restore);

    await tap(tester, 'drive_backup_restore');
    await tap(tester, 'drive_backup_restore_confirm');
    verify(cubit.restore).called(1);
  });

  testWidgets('blocks the app until it is restarted', (tester) async {
    final changes = StreamController<DriveBackupState>();
    addTearDown(changes.close);
    await pump(tester, status: connected, changes: changes.stream);
    changes.add(
      DriveBackupState(status: connected.copyWith(restartRequired: true)),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('drive_backup_restart_dialog')),
      findsOneWidget,
    );
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('drive_backup_restart_dialog')),
      findsOneWidget,
    );
  });
}
