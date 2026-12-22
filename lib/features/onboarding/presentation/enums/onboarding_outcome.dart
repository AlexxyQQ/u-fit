import 'package:easy_localization/easy_localization.dart';

import '../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../core/presentation/design/enums/status_tone.dart';

enum OnboardingOutcome {
  ready,
  paired,
  saved,
  watchRejected;

  bool get celebrates => this != watchRejected;

  StatusTone get tone => celebrates ? StatusTone.success : StatusTone.error;

  String get message => switch (this) {
    ready => LocaleKeys.features_onboarding_done_ready,
    paired => LocaleKeys.features_onboarding_done_paired,
    saved => LocaleKeys.features_onboarding_done_saved,
    watchRejected => LocaleKeys.features_onboarding_done_watchRejected,
  }.tr();
}
