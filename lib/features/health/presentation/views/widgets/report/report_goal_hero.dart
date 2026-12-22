import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../../domain/entities/health_day.dart';
import '../../../bloc/health_report_cubit.dart';
import '../../../enums/health_metric.dart';
import 'report_today_value.dart';

class ReportGoalHero extends StatelessWidget {
  const ReportGoalHero({
    required this.state,
    required this.day,
    required this.value,
    super.key,
  });

  final HealthReportState state;
  final HealthDay day;
  final int value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final locale = Localizations.localeOf(context).toString();
    final report = state.report;
    final goal = state.goal;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Center(
          child: goal == null
              ? ReportTodayValue(
                  text: report.show(value: value, locale: locale),
                )
              : SizedBox.square(
                  dimension: 148,
                  child: Center(
                    child: ActivityRing(
                      progress: value / goal,
                      color: report.tint(scheme: scheme),
                      size: 140.64,
                      stroke: 13.32,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Column(
                            children: [
                              if (report.ringGlyph case final glyph?)
                                GlyphIcon(
                                  glyph: glyph,
                                  size: 18,
                                  color: Color.lerp(
                                    report.tint(scheme: scheme),
                                    scheme.onSurface,
                                    0.28,
                                  )!,
                                ),
                              ReportTodayValue(
                                text: state.metric == HealthMetric.calories
                                    ? '$value'
                                    : NumberFormat.decimalPattern(
                                        locale,
                                      ).format(value),
                                size: 26,
                              ),
                              Text(
                                report.ringLabel(goal: goal, locale: locale) ??
                                    '',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontSize: 11,
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
        ),
        StatStrip(
          items: report.heroStats(
            day: day,
            goal: goal,
            locale: locale,
            scheme: scheme,
          ),
        ),
      ],
    );
  }
}
