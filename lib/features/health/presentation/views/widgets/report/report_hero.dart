import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../bloc/health_report_cubit.dart';
import '../../../enums/health_metric.dart';
import 'report_goal_hero.dart';
import 'report_heart_hero.dart';
import 'report_oxygen_hero.dart';
import 'report_pressure_hero.dart';
import 'report_sleep_hero.dart';
import 'report_stress_hero.dart';
import 'report_today_value.dart';

class ReportHero extends StatelessWidget {
  const ReportHero({required this.state, super.key});

  final HealthReportState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tint = state.report.tint(scheme: theme.colorScheme);
    final today = state.week.first;
    final value = state.valueOf(today);
    final day = today.day;
    return Card(
      key: const Key('health_hero'),
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: BorderSide(color: tint.withValues(alpha: 0.32)),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.topRight,
            radius: 1.2,
            colors: [tint.withValues(alpha: 0.22), tint.withValues(alpha: 0)],
            stops: const [0, 0.7],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: day == null || value == null
              ? Column(
                  children: [
                    ReportTodayValue(
                      text: LocaleKeys.features_health_none.tr(),
                    ),
                    Text(
                      LocaleKeys.features_health_unread.tr(),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                )
              : switch (state.metric) {
                  HealthMetric.steps || HealthMetric.calories => ReportGoalHero(
                    state: state,
                    day: day,
                    value: value,
                  ),
                  HealthMetric.heart => ReportHeartHero(
                    state: state,
                    day: day,
                    average: value,
                  ),
                  HealthMetric.sleep => ReportSleepHero(
                    state: state,
                    day: day,
                    minutes: value,
                  ),
                  HealthMetric.spo2 => ReportOxygenHero(
                    state: state,
                    oxygen: value,
                  ),
                  HealthMetric.bp => ReportPressureHero(
                    systolic: value,
                    diastolic: day.diastolic,
                  ),
                  HealthMetric.stress => ReportStressHero(score: value),
                },
        ),
      ),
    );
  }
}
