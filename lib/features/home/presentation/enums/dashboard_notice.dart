import 'package:easy_localization/easy_localization.dart';

import '../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../core/presentation/design/enums/status_tone.dart';

enum DashboardNotice {
  buzzing,
  findFailed,
  syncFailed,
  restored,
  restoreFailed;

  String get message => switch (this) {
    buzzing => LocaleKeys.features_home_dashboard_notices_buzzing,
    findFailed => LocaleKeys.features_home_dashboard_notices_findFailed,
    syncFailed => LocaleKeys.features_home_dashboard_notices_syncFailed,
    restored => LocaleKeys.features_home_dashboard_notices_restored,
    restoreFailed => LocaleKeys.features_home_dashboard_notices_restoreFailed,
  }.tr();

  StatusTone get tone => this == buzzing || this == restored
      ? StatusTone.success
      : StatusTone.error;
}
