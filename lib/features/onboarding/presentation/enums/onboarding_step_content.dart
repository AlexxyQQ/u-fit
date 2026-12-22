import 'package:easy_localization/easy_localization.dart';

import '../../../../config/constants/gen/locale_keys.g.dart';
import '../../domain/enums/onboarding_step.dart';

extension OnboardingStepContent on OnboardingStep {
  String get headline => switch (this) {
    OnboardingStep.watch => LocaleKeys.features_onboarding_watch_title,
    OnboardingStep.permissions =>
      LocaleKeys.features_onboarding_permissions_title,
    OnboardingStep.forwarding =>
      LocaleKeys.features_onboarding_forwarding_title,
    OnboardingStep.about => LocaleKeys.features_onboarding_about_title,
    OnboardingStep.face => LocaleKeys.features_onboarding_face_title,
    OnboardingStep.review => LocaleKeys.features_onboarding_review_title,
  }.tr();

  String get label => switch (this) {
    OnboardingStep.watch => LocaleKeys.features_onboarding_review_watch.tr(),
    OnboardingStep.face => LocaleKeys.features_onboarding_review_face.tr(),
    _ => headline,
  };
}
