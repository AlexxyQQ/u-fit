import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../../domain/entities/health_day.dart';
import '../../../bloc/health_report_cubit.dart';
import 'report_today_value.dart';

class ReportHeartHero extends StatelessWidget {
  const ReportHeartHero({
    required this.state,
    required this.day,
    required this.average,
    super.key,
  });

  static const int floor = 40;

  final HealthReportState state;
  final HealthDay day;
  final int average;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final locale = Localizations.localeOf(context).toString();
    final format = NumberFormat.decimalPattern(locale);
    final top = state.maxHeartRate;
    final low = day.heartLow;
    final high = day.heartHigh;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Row(
          spacing: 10,
          children: [
            ReportTodayValue(text: format.format(average)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    LocaleKeys.features_health_heart_unit.tr(),
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    LocaleKeys.features_health_stat_average.tr(),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        if (top == null)
          StatStrip(
            items: state.report.heroStats(
              day: day,
              goal: null,
              locale: locale,
              scheme: scheme,
            ),
          )
        else
          BandScale(
            min: floor.toDouble(),
            max: top.toDouble(),
            bands: [
              for (final zone in HeartZone.values)
                ScaleBand(
                  upTo: zone.share * top,
                  color: zone.color(scheme),
                  label: LocaleKeys.features_health_heart_zone.tr(
                    namedArgs: {'zone': format.format(zone.index + 1)},
                  ),
                ),
            ],
            marks: [
              if (low != null)
                ScaleMark(
                  value: low.clamp(floor, top).toDouble(),
                  caption: LocaleKeys.features_health_heart_lowMark.tr(
                    namedArgs: {'bpm': format.format(low)},
                  ),
                ),
              ScaleMark(value: average.clamp(floor, top).toDouble()),
              if (high != null)
                ScaleMark(
                  value: high.clamp(floor, top).toDouble(),
                  caption: LocaleKeys.features_health_heart_highMark.tr(
                    namedArgs: {'bpm': format.format(high)},
                  ),
                ),
            ],
            semanticLabel: LocaleKeys.features_health_heart_scale.tr(
              namedArgs: {
                'low': state.report.whole(value: low, locale: locale),
                'average': format.format(average),
                'high': state.report.whole(value: high, locale: locale),
              },
            ),
          ),
      ],
    );
  }
}
