import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../core/presentation/presentation_exports.dart';
import '../../bloc/about_you_cubit.dart';

class AboutStats extends StatelessWidget {
  const AboutStats({required this.state, super.key});

  final AboutYouState state;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context).toString();
    final number = NumberFormat.decimalPattern(locale);
    final daily = state.dailyKcal;
    final km = state.goalKm;
    return Card(
      key: const Key('about_stats'),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: StatStrip(
          items: [
            if (state.adult)
              StatItem(
                icon: Icons.local_fire_department_outlined,
                value: LocaleKeys.features_aboutYou_kcal.tr(
                  namedArgs: {'value': number.format(state.restingKcalShown)},
                ),
                label: LocaleKeys.features_aboutYou_atRest.tr(),
                tint: TintColors.calories,
              ),
            if (state.adult && daily != null)
              StatItem(
                icon: Icons.wb_sunny_outlined,
                value: LocaleKeys.features_aboutYou_kcal.tr(
                  namedArgs: {'value': number.format(daily)},
                ),
                label: LocaleKeys.features_aboutYou_perDay.tr(),
                tint: TintColors.sun,
              ),
            StatItem(
              icon: Icons.favorite_outline,
              value: LocaleKeys.features_aboutYou_bpm.tr(
                namedArgs: {'value': '${state.maxHeartRate}'},
              ),
              label: LocaleKeys.features_aboutYou_maxHeartRate.tr(),
              tint: TintColors.heart,
            ),
            StatItem(
              icon: Icons.straighten_rounded,
              value: LocaleKeys.features_aboutYou_cm.tr(
                namedArgs: {'value': '${state.stepLengthCm.round()}'},
              ),
              label: LocaleKeys.features_aboutYou_stepLength.tr(),
              tint: scheme.tertiary,
            ),
            if (km != null)
              StatItem(
                icon: Icons.route_outlined,
                value: LocaleKeys.features_aboutYou_distance.tr(
                  namedArgs: {'km': NumberFormat('0.0', locale).format(km)},
                ),
                label: LocaleKeys.features_aboutYou_distanceLabel.tr(
                  namedArgs: {'steps': number.format(state.stepGoal)},
                ),
                tint: TintColors.rem,
              ),
          ],
        ),
      ),
    );
  }
}
