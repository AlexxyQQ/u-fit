import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../enums/pressure_level.dart';
import 'report_chip.dart';

class ReportPressureHero extends StatelessWidget {
  const ReportPressureHero({
    required this.systolic,
    required this.diastolic,
    super.key,
  });

  final int systolic;
  final int? diastolic;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final diastolic = this.diastolic;
    final level = PressureLevel.of(systolic: systolic, diastolic: diastolic);
    final caption = theme.textTheme.labelSmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final normal = LocaleKeys.features_health_bp_normal.tr();
    final high = LocaleKeys.features_health_bp_high.tr();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        ReportChip(good: level == PressureLevel.normal, label: level.label),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 4,
          children: [
            Text(
              LocaleKeys.features_health_bp_systolicCap.tr(),
              style: caption,
            ),
            BandScale(
              min: 90,
              max: 160,
              bands: [
                ScaleBand(
                  upTo: PressureLevel.raisedSystolic.toDouble(),
                  color: scheme.tertiary,
                  label: normal,
                ),
                ScaleBand(
                  upTo: PressureLevel.highSystolic.toDouble(),
                  color: WatchColors.caution,
                  label: LocaleKeys.features_health_bp_raised.tr(),
                ),
                ScaleBand(upTo: 160, color: scheme.error, label: high),
              ],
              marks: [
                ScaleMark(value: systolic.toDouble(), caption: '$systolic'),
              ],
              semanticLabel: LocaleKeys.features_health_bp_systolicScale.tr(
                namedArgs: {'level': '$systolic'},
              ),
            ),
          ],
        ),
        if (diastolic != null)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 4,
            children: [
              Text(
                LocaleKeys.features_health_bp_diastolicCap.tr(),
                style: caption,
              ),
              BandScale(
                min: 50,
                max: 100,
                bands: [
                  ScaleBand(
                    upTo: PressureLevel.highDiastolic.toDouble(),
                    color: scheme.tertiary,
                    label: normal,
                  ),
                  ScaleBand(upTo: 100, color: scheme.error, label: high),
                ],
                marks: [
                  ScaleMark(value: diastolic.toDouble(), caption: '$diastolic'),
                ],
                semanticLabel: LocaleKeys.features_health_bp_diastolicScale.tr(
                  namedArgs: {'level': '$diastolic'},
                ),
              ),
            ],
          ),
      ],
    );
  }
}
