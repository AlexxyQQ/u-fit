import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../bloc/health_report_cubit.dart';

class ReportLegend extends StatelessWidget {
  const ReportLegend({required this.state, super.key});

  final HealthReportState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final locale = Localizations.localeOf(context).toString();
    final report = state.report;
    final goal = state.goal;
    final band = state.band;
    final series = report.seriesNames(locale: locale);
    final small = theme.textTheme.labelSmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    if (state.values.isEmpty) {
      return Text(LocaleKeys.features_health_emptyWeek.tr(), style: small);
    }
    final dashed = SizedBox(
      width: 18,
      child: DashedLine(color: scheme.onSurfaceVariant),
    );
    return Wrap(
      spacing: AppSpacing.lg,
      runSpacing: AppSpacing.xs,
      children: [
        for (final (swatch, text) in [
          if (series != null) ...[
            (
              SizedBox(
                width: 18,
                height: 2,
                child: ColoredBox(color: report.tint(scheme: scheme)),
              ),
              series.$1,
            ),
            (dashed, series.$2),
          ] else if (goal != null) ...[
            (
              dashed,
              LocaleKeys.features_health_goalLegend.tr(
                namedArgs: {
                  'goal': report.goalText(goal: goal, locale: locale),
                },
              ),
            ),
            (
              Icon(
                Icons.check_rounded,
                size: 12,
                color: scheme.onSurfaceVariant,
              ),
              LocaleKeys.features_health_metLegend.tr(),
            ),
          ] else if (band != null)
            (
              DecoratedBox(
                decoration: BoxDecoration(
                  color: scheme.tertiary.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
                child: const SizedBox(width: 14, height: 10),
              ),
              LocaleKeys.features_health_usualLegend.tr(
                namedArgs: {'band': report.bandText(locale: locale)},
              ),
            ),
        ])
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [
              swatch,
              Flexible(child: Text(text, style: small)),
            ],
          ),
      ],
    );
  }
}
