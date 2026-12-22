import 'package:flutter/material.dart';

import '../../../../domain/entities/health_day.dart';
import '../../../bloc/health_report_cubit.dart';
import '../../../enums/health_metric.dart';
import '../../../enums/stress_level.dart';
import 'mini_stages.dart';
import 'report_pair_bars.dart';
import 'report_range_bar.dart';
import 'report_track.dart';

class ReportDayPicture extends StatelessWidget {
  const ReportDayPicture({
    required this.state,
    required this.day,
    required this.value,
    super.key,
  });

  static const double heartFrom = 40;
  static const double heartTo = 160;

  final HealthReportState state;
  final HealthDay day;
  final int value;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final scheme = Theme.of(context).colorScheme;
    final report = state.report;
    final tint = report.tint(scheme: scheme);
    final goal = state.goal;
    final custom = report.dayPicture(
      day: day,
      value: value,
      goal: goal,
      locale: locale,
      scheme: scheme,
    );
    if (custom != null) {
      return custom;
    }
    if (state.metric == HealthMetric.heart) {
      final low = day.heartLow;
      final high = day.heartHigh;
      return low == null || high == null
          ? const SizedBox.shrink()
          : ReportRangeBar(
              low: low,
              high: high,
              mid: value,
              from: heartFrom,
              to: heartTo,
              color: tint,
            );
    }
    switch (state.metric) {
      case HealthMetric.spo2:
        return ReportRangeBar(
          low: value,
          high: value,
          mid: value,
          from: 90,
          to: 100,
          color: tint,
        );
      case HealthMetric.bp:
        return ReportPairBars(
          systolic: value,
          diastolic: day.diastolic,
          color: tint,
        );
      case HealthMetric.stress:
        return ReportTrack.filled(
          share: value / 100,
          color: StressLevel.of(score: value).color(scheme: scheme),
        );
      case _:
        break;
    }
    final stages = report.stages(day: day, locale: locale);
    if (stages != null) {
      return ReportTrack(
        share: goal == null ? 1 : value / goal,
        child: MiniStages(stages: stages, radius: 3),
      );
    }
    return goal == null
        ? const SizedBox.shrink()
        : ReportTrack.filled(share: value / goal, color: tint);
  }
}
