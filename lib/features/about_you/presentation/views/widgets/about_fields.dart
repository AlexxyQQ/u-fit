import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../core/presentation/presentation_exports.dart';
import '../../bloc/about_you_cubit.dart';

class AboutFields extends StatelessWidget {
  const AboutFields({required this.state, super.key});

  final AboutYouState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cubit = context.read<AboutYouCubit>();
    final goal = state.stepGoal;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.lg,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.sm,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.lg,
              children: [
                Text(
                  LocaleKeys.features_watchControls_sex.tr(),
                  style: theme.textTheme.titleSmall,
                ),
                SizedBox(
                  width: MediaQuery.textScalerOf(context).scale(176),
                  child: SegmentedChoice<int>(
                    identifier: 'about_sex',
                    options: const [0, 1],
                    selected: state.sex,
                    labelOf: (sex) =>
                        (sex == 0
                                ? LocaleKeys.features_watchControls_sexMale
                                : LocaleKeys.features_watchControls_sexFemale)
                            .tr(),
                    onSelected: (sex) => cubit.changeProfile(sex: sex),
                  ),
                ),
              ],
            ),
            const Divider(height: 1),
            NumberScrub(
              identifier: 'about_age',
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
              identifier: 'about_height',
              label: LocaleKeys.features_onboarding_about_height.tr(),
              unit: LocaleKeys.features_onboarding_about_cm.tr(),
              value: state.heightCm,
              min: 100,
              max: 220,
              majorTick: 10,
              onChanged: (height) => cubit.changeProfile(heightCm: height),
            ),
            const Divider(height: 1),
            NumberScrub(
              identifier: 'about_weight',
              label: LocaleKeys.features_onboarding_about_weight.tr(),
              unit: LocaleKeys.features_onboarding_about_kg.tr(),
              value: state.weightKg,
              min: 30,
              max: 200,
              majorTick: 25,
              onChanged: (weight) => cubit.changeProfile(weightKg: weight),
            ),
            if (goal != null) ...[
              const Divider(height: 1),
              NumberScrub(
                identifier: 'about_step_goal',
                label: LocaleKeys.features_watchSettings_stepGoal.tr(),
                value: goal,
                min: 1000,
                max: 30000,
                step: 1000,
                majorTick: 5000,
                onChanged: (steps) => cubit.changeStepGoal(steps: steps),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
