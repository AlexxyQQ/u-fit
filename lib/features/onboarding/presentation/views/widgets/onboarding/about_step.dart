import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../../domain/enums/onboarding_step.dart';
import '../../../bloc/onboarding_cubit.dart';
import '../../../enums/onboarding_step_content.dart';
import 'bmi_card.dart';
import 'setup_chip.dart';
import 'step_card.dart';
import 'step_layout.dart';

class AboutStep extends StatelessWidget {
  const AboutStep({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cubit = context.read<OnboardingCubit>();
    return BlocBuilder<OnboardingCubit, OnboardingState>(
      builder: (context, state) {
        final goal = state.stepGoal;
        return StepLayout(
          headline: OnboardingStep.about.headline,
          spacing: AppSpacing.md,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: [
                SetupChip(
                  direction: Axis.horizontal,
                  icon: Icons.route_outlined,
                  tint: theme.colorScheme.secondary,
                  label: LocaleKeys.features_onboarding_uses_distance.tr(),
                ),
                SetupChip(
                  direction: Axis.horizontal,
                  icon: Icons.local_fire_department_outlined,
                  tint: TintColors.calories,
                  label: LocaleKeys.features_onboarding_uses_calories.tr(),
                ),
                SetupChip(
                  direction: Axis.horizontal,
                  icon: Icons.lock_outline_rounded,
                  tint: theme.colorScheme.tertiary,
                  label: LocaleKeys.features_onboarding_uses_shared.tr(),
                ),
              ],
            ),
            Expanded(
              child: StepCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Row(
                      spacing: AppSpacing.lg,
                      children: [
                        Text(
                          LocaleKeys.features_watchControls_sex.tr(),
                          style: theme.textTheme.titleSmall,
                        ),
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                maxWidth: MediaQuery.textScalerOf(
                                  context,
                                ).scale(176),
                              ),
                              child: SegmentedChoice<int>(
                                identifier: 'onboarding_sex',
                                options: const [0, 1],
                                selected: state.sex,
                                labelOf: (sex) =>
                                    (sex == 0
                                            ? LocaleKeys
                                                  .features_watchControls_sexMale
                                            : LocaleKeys
                                                  .features_watchControls_sexFemale)
                                        .tr(),
                                onSelected: (sex) =>
                                    cubit.changeProfile(sex: sex),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 1),
                    NumberScrub(
                      identifier: 'onboarding_age',
                      label: LocaleKeys.features_watchControls_age.tr(),
                      unit: LocaleKeys.features_onboarding_about_years.tr(),
                      value: state.age,
                      min: 5,
                      max: 100,
                      majorTick: 10,
                      onChanged: (age) => cubit.changeProfile(age: age),
                    ),
                    const Divider(height: 1),
                    NumberScrub(
                      identifier: 'onboarding_height',
                      label: LocaleKeys.features_onboarding_about_height.tr(),
                      unit: LocaleKeys.features_onboarding_about_cm.tr(),
                      value: state.heightCm,
                      min: 100,
                      max: 220,
                      majorTick: 10,
                      onChanged: (height) =>
                          cubit.changeProfile(heightCm: height),
                    ),
                    const Divider(height: 1),
                    NumberScrub(
                      identifier: 'onboarding_weight',
                      label: LocaleKeys.features_onboarding_about_weight.tr(),
                      unit: LocaleKeys.features_onboarding_about_kg.tr(),
                      value: state.weightKg,
                      min: 30,
                      max: 200,
                      majorTick: 25,
                      onChanged: (weight) =>
                          cubit.changeProfile(weightKg: weight),
                    ),
                    const Divider(height: 1),
                    if (goal != null)
                      NumberScrub(
                        identifier: 'onboarding_step_goal',
                        label: LocaleKeys.features_watchSettings_stepGoal.tr(),
                        value: goal,
                        min: 1000,
                        max: 30000,
                        step: 1000,
                        majorTick: 5000,
                        onChanged: (steps) =>
                            cubit.changeStepGoal(steps: steps),
                      )
                    else
                      Text(
                        LocaleKeys.features_onboarding_about_goalNeedsWatch
                            .tr(),
                        style: theme.textTheme.bodySmall,
                      ),
                  ],
                ),
              ),
            ),
            BmiCard(
              heightCm: state.heightCm,
              weightKg: state.weightKg,
              age: state.age,
              nudge: false,
            ),
          ],
        );
      },
    );
  }
}
