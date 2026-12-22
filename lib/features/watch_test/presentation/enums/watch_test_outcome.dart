import 'package:easy_localization/easy_localization.dart';

import '../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../core/presentation/design/enums/status_tone.dart';

enum WatchTestOutcome {
  notificationSent,
  callShown,
  callEnded,
  missedCallSent,
  rawFrameSent,
  rejectedByWatch,
  skipped,
  failed;

  bool get isProblem => this == skipped || this == failed;

  StatusTone get tone => isProblem || this == rejectedByWatch
      ? StatusTone.error
      : StatusTone.success;

  String get message => switch (this) {
    notificationSent =>
      LocaleKeys.features_watchTest_outcomes_notificationSent.tr(),
    callShown => LocaleKeys.features_watchTest_outcomes_callShown.tr(),
    callEnded => LocaleKeys.features_watchTest_outcomes_callEnded.tr(),
    missedCallSent =>
      LocaleKeys.features_watchTest_outcomes_missedCallSent.tr(),
    rawFrameSent => LocaleKeys.features_watchTest_outcomes_rawFrameSent.tr(),
    rejectedByWatch =>
      LocaleKeys.features_watchTest_outcomes_rejectedByWatch.tr(),
    skipped => LocaleKeys.features_watchTest_outcomes_skipped.tr(),
    failed => LocaleKeys.features_watchTest_outcomes_failed.tr(),
  };
}
