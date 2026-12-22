import 'package:easy_localization/easy_localization.dart';

import '../../../../config/constants/gen/locale_keys.g.dart';

enum DriveBackupOperation {
  connecting,
  disconnecting,
  backingUp,
  restoring;

  String get label => switch (this) {
    connecting => LocaleKeys.features_driveBackup_connecting.tr(),
    disconnecting => LocaleKeys.features_driveBackup_disconnecting.tr(),
    backingUp => LocaleKeys.features_driveBackup_backingUp.tr(),
    restoring => LocaleKeys.features_driveBackup_restoring.tr(),
  };
}
