import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../../domain/entities/health_day.dart';
import '../../../bloc/health_report_cubit.dart';
import 'mini_stages.dart';
import 'report_goal_chip.dart';
import 'report_sleep_window.dart';
import 'report_today_value.dart';

class ReportSleepHero extends StatelessWidget {
  const ReportSleepHero({
    required this.state,
    required this.day,
    required this.minutes,
    super.key,
  });

  final HealthReportState state;
  final HealthDay day;
  final int minutes;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final locale = Localizations.localeOf(context).toString();
    final report = state.report;
    final goal = state.goal;
    final met = goal != null && minutes >= goal;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Row(
          spacing: 10,
          children: [
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: ReportTodayValue(
                    text: report.show(value: minutes, locale: locale),
                  ),
                ),
              ),
            ),
            if (goal != null)
              Flexible(
                child: ReportGoalChip(
                  met: met,
                  label: LocaleKeys.features_health_goalLegend.tr(
                    namedArgs: {
                      'goal': report.goalText(goal: goal, locale: locale),
                    },
                  ),
                ),
              ),
          ],
        ),
        MiniStages(
          stages: report.stages(day: day, locale: locale) ?? const [],
          height: 16,
        ),
        ReportSleepWindow(
          bedtime: day.sleepStart,
          wake: day.sleepEnd,
          locale: locale,
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.sm,
          children: [
            for (final (value, label, tint) in [
              (
                day.deepMinutes,
                LocaleKeys.features_health_sleep_deep,
                TintColors.deep,
              ),
              (
                day.lightMinutes,
                LocaleKeys.features_health_sleep_light,
                TintColors.light,
              ),
              (
                day.remMinutes,
                LocaleKeys.features_health_sleep_rem,
                TintColors.rem,
              ),
            ])
              Expanded(
                child: MergeSemantics(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 18,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 6),
                        decoration: BoxDecoration(
                          color: tint,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      Text(
                        report.show(value: value ?? 0, locale: locale),
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontSize: 14,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      Text(
                        label.tr(),
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontSize: 11,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
