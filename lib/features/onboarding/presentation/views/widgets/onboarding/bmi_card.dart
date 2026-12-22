import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../enums/bmi_band.dart';
import '../../../models/bmi_reading.dart';
import 'step_card.dart';

class BmiCard extends StatelessWidget {
  const BmiCard({
    required this.heightCm,
    required this.weightKg,
    required this.age,
    this.nudge = true,
    super.key,
  });

  final int heightCm;
  final int weightKg;
  final int age;
  final bool nudge;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final reading = BmiReading(heightCm: heightCm, weightKg: weightKg);
    final band = reading.band;
    final value = reading.value.toStringAsFixed(1);
    final adult = age >= 18;
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final lose = LocaleKeys.features_onboarding_about_nudge_lose.tr(
      namedArgs: {'kg': reading.fivePercentKg.toStringAsFixed(1)},
    );
    final advice = [
      if (!adult)
        LocaleKeys.features_onboarding_about_underAge.tr()
      else ...[
        LocaleKeys.features_onboarding_about_healthyWeight.tr(
          namedArgs: {
            'low': '${reading.healthyLowKg}',
            'high': '${reading.healthyHighKg}',
          },
        ),
        if (nudge)
          ...switch (band) {
            BmiBand.below => [
              LocaleKeys.features_onboarding_about_nudge_below.tr(),
            ],
            BmiBand.healthy => const <String>[],
            BmiBand.above => [lose],
            BmiBand.wellAbove => [
              lose,
              LocaleKeys.features_onboarding_about_nudge_doctor.tr(),
            ],
          },
      ],
    ];
    return StepCard(
      key: const Key('onboarding_bmi'),
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: nudge ? AppSpacing.md : AppSpacing.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.xs,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            children: [
              Text.rich(
                TextSpan(
                  text: '${LocaleKeys.features_onboarding_about_bmi.tr()}  ',
                  style: theme.textTheme.titleSmall,
                  children: [
                    TextSpan(
                      text: value,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontSize: nudge ? 30 : 22,
                      ),
                    ),
                  ],
                ),
              ),
              if (adult)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 6,
                  children: [
                    StatusMark(tone: band.tone),
                    Text(band.title, style: theme.textTheme.titleSmall),
                  ],
                ),
            ],
          ),
          if (adult)
            BandScale(
              min: 15,
              max: 40,
              semanticLabel: LocaleKeys.features_onboarding_about_scale.tr(
                namedArgs: {'value': value, 'band': band.title},
              ),
              bands: [
                for (final each in BmiBand.values)
                  ScaleBand(
                    upTo: math.min(each.upTo, 40),
                    color: each.color(scheme),
                    label: each.title,
                  ),
              ],
              marks: [ScaleMark(value: reading.value)],
            ),
          for (final line in advice) Text(line, style: muted),
        ],
      ),
    );
  }
}
