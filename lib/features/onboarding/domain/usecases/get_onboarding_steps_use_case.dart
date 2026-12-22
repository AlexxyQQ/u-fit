import 'package:injectable/injectable.dart';

import '../../../../core/services/platform_capabilities/domain/platform_capabilities.dart';
import '../enums/onboarding_step.dart';

@lazySingleton
class GetOnboardingStepsUseCase {
  const GetOnboardingStepsUseCase({required IPlatformCapabilities capabilities})
    : _capabilities = capabilities;

  final IPlatformCapabilities _capabilities;

  List<OnboardingStep> call() => [
    for (final step in OnboardingStep.values)
      if (_capabilities.canForwardPhoneEvents || !step.needsPhoneEvents) step,
  ];
}
