import 'package:easy_localization/easy_localization.dart';

import '../../../../config/constants/gen/locale_keys.g.dart';

enum DriveBackupOperation {
  connecting,
  disconnecting,
  backingUp,
  restoring,
  savingLocal,
  restoringLocal;

  String get label => switch (this) {
    connecting => LocaleKeys.features_driveBackup_connecting.tr(),
    disconnecting => LocaleKeys.features_driveBackup_disconnecting.tr(),
    backingUp => LocaleKeys.features_driveBackup_backingUp.tr(),
    restoring => LocaleKeys.features_driveBackup_restoring.tr(),
    savingLocal => LocaleKeys.features_driveBackup_savingLocal.tr(),
    restoringLocal => LocaleKeys.features_driveBackup_restoringLocal.tr(),
  };
}
