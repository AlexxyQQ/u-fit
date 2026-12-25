import 'package:easy_localization/easy_localization.dart';

import '../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../core/presentation/design/enums/status_tone.dart';

enum WorkoutNotice {
  saved,
  saveFailed,
  stravaLater,
  notFound,
  edited,
  editFailed,
  deleted,
  deleteFailed;

  String get message => switch (this) {
    saved => LocaleKeys.features_exercise_toast_saved,
    saveFailed => LocaleKeys.features_exercise_toast_saveFailed,
    stravaLater => LocaleKeys.features_exercise_toast_stravaLater,
    notFound => LocaleKeys.features_exercise_toast_notFound,
    edited => LocaleKeys.features_exercise_toast_edited,
    editFailed => LocaleKeys.features_exercise_toast_editFailed,
    deleted => LocaleKeys.features_exercise_toast_deleted,
    deleteFailed => LocaleKeys.features_exercise_toast_deleteFailed,
  }.tr();

  StatusTone get tone => switch (this) {
    saved || edited || deleted => StatusTone.success,
    saveFailed || notFound || editFailed || deleteFailed => StatusTone.error,
    stravaLater => StatusTone.info,
  };
}
