import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:injectable/injectable.dart';

import '../../domain/enums/drive_backup_trigger.dart';
import '../../domain/usecases/backup_to_drive_use_case.dart';
import '../../domain/usecases/get_drive_connection_use_case.dart';

@lazySingleton
class DriveAutoBackupObserver with WidgetsBindingObserver {
  DriveAutoBackupObserver({
    required GetDriveConnectionUseCase connection,
    required BackupToDriveUseCase backup,
    @ignoreParam Duration delay = defaultDelay,
  }) : _connection = connection,
       _backup = backup,
       _delay = delay;

  static const Duration defaultDelay = Duration(seconds: 30);

  final GetDriveConnectionUseCase _connection;
  final BackupToDriveUseCase _backup;
  final Duration _delay;
  Timer? _timer;

  void install() {
    WidgetsBinding.instance.addObserver(this);
    unawaited(start());
  }

  Future<void> start() async {
    await _connection();
    schedule();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      schedule();
    } else if (state == AppLifecycleState.paused) {
      _timer?.cancel();
    }
  }

  void schedule() {
    _timer?.cancel();
    final status = _connection.current;
    if (status.connected && status.autoBackup) {
      _timer = Timer(
        _delay,
        () => unawaited(_backup(trigger: DriveBackupTrigger.automatic)),
      );
    }
  }

  @disposeMethod
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
  }
}
