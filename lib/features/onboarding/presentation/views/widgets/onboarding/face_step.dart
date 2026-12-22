import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../../../app_settings/presentation/bloc/theme_cubit.dart';
import '../../../../domain/enums/onboarding_step.dart';
import '../../../bloc/onboarding_cubit.dart';
import '../../../enums/onboarding_step_content.dart';
import 'face_slots.dart';
import 'step_layout.dart';
import 'watch_hero.dart';

class FaceStep extends StatelessWidget {
  const FaceStep({super.key});

  static const int _columns = 3;
  static const double _minHero = 80;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colour = context.watch<ThemeCubit>().state;
    final selected = context.select<OnboardingCubit, WatchFaceStyle>(
      (cubit) => cubit.state.face,
    );
    return StepLayout(
      headline: OnboardingStep.face.headline,
      children: [
        const Expanded(
          child: SizedBox(
            height: _minHero,
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: WatchHero(size: 204),
              ),
            ),
          ),
        ),
        const FaceSlots(),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.xs,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              children: [
                Text(
                  LocaleKeys.features_onboarding_face_label.tr(),
                  style: theme.textTheme.titleSmall,
                ),
                Text(
                  colour.colourName,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
            SeedPicker(
              identifier: 'onboarding_colour',
              selected: colour.seed,
              onSelected: (argb) =>
                  unawaited(context.read<ThemeCubit>().changeSeed(argb: argb)),
            ),
          ],
        ),
        Column(
          spacing: AppSpacing.sm,
          children: [
            for (
              var first = 0;
              first < WatchFaceStyle.values.length;
              first += _columns
            )
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.sm,
                  children: [
                    for (final face
                        in WatchFaceStyle.values.skip(first).take(_columns))
                      Expanded(
                        child: SelectionTile(
                          identifier: 'onboarding_face_${face.name}',
                          label: face.title,
                          selected: face == selected,
                          onTap: () => context
                              .read<OnboardingCubit>()
                              .chooseFace(face: face),
                          child: SizedBox.square(
                            dimension: 58,
                            child: WatchDial(
                              face: face,
                              accent: Color(colour.seed),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}
