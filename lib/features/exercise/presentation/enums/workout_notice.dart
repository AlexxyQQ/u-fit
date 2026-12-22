import 'package:easy_localization/easy_localization.dart';

import '../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../core/presentation/design/enums/status_tone.dart';

enum WorkoutNotice {
  saved,
  saveFailed,
  stravaLater,
  notFound;

  String get message => switch (this) {
    saved => LocaleKeys.features_exercise_toast_saved,
    saveFailed => LocaleKeys.features_exercise_toast_saveFailed,
    stravaLater => LocaleKeys.features_exercise_toast_stravaLater,
    notFound => LocaleKeys.features_exercise_toast_notFound,
  }.tr();

  StatusTone get tone => switch (this) {
    saved => StatusTone.success,
    saveFailed || notFound => StatusTone.error,
    stravaLater => StatusTone.info,
  };
}
