import 'package:easy_localization/easy_localization.dart';

import '../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../core/presentation/design/enums/status_tone.dart';

enum HealthNotice {
  edited,
  metricDeleted,
  dayDeleted,
  failed;

  String message({required String metric}) => switch (this) {
    edited => LocaleKeys.features_health_edit_edited.tr(),
    metricDeleted => LocaleKeys.features_health_edit_metricDeleted.tr(
      namedArgs: {'metric': metric},
    ),
    dayDeleted => LocaleKeys.features_health_edit_dayDeleted.tr(),
    failed => LocaleKeys.features_health_edit_failed.tr(),
  };

  StatusTone get tone => this == failed ? StatusTone.error : StatusTone.success;
}
