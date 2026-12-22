import 'package:easy_localization/easy_localization.dart';

import '../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../core/presentation/design/enums/status_tone.dart';

enum WatchFacesNotice {
  switched,
  switchNotConfirmed,
  uploadDone,
  customApplied,
  uploadCancelled,
  failed;

  StatusTone get tone => switch (this) {
    switched || uploadDone || customApplied => StatusTone.success,
    switchNotConfirmed || uploadCancelled => StatusTone.info,
    failed => StatusTone.error,
  };

  String get message => switch (this) {
    switched => LocaleKeys.features_watchFaces_notices_switched.tr(),
    switchNotConfirmed =>
      LocaleKeys.features_watchFaces_notices_switchNotConfirmed.tr(),
    uploadDone => LocaleKeys.features_watchFaces_notices_uploadDone.tr(),
    customApplied => 'features.watchFaces.notices.customApplied'.tr(),
    uploadCancelled =>
      LocaleKeys.features_watchFaces_notices_uploadCancelled.tr(),
    failed => LocaleKeys.features_watchFaces_notices_failed.tr(),
  };
}
