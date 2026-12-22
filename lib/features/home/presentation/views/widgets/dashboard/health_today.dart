import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../../../health/presentation/enums/health_metric.dart';
import '../../../../../health/presentation/reports/bp_report.dart';
import '../../../../../health/presentation/reports/spo2_report.dart';
import '../../../../../health/presentation/reports/stress_report.dart';
import '../../../bloc/watch_dashboard_cubit.dart';
import 'health_tile.dart';
import 'heart_range_bar.dart';
import 'sleep_stage_bar.dart';

class HealthToday extends StatelessWidget {
  const HealthToday({
    required this.state,
    required this.now,
    required this.connected,
    this.showEstimates = true,
    super.key,
  });

  final WatchDashboardState state;
  final DateTime now;
  final bool connected;

  /// Whether the experimental blood oxygen, pressure and stress tiles show.
  final bool showEstimates;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final locale = Localizations.localeOf(context).toString();
    final day = state.dayOf(date: now);
    final none = LocaleKeys.features_home_dashboard_none.tr();
    final unread = LocaleKeys.features_home_dashboard_unread.tr();
    final count = NumberFormat.decimalPattern(locale);
    String duration(int minutes) =>
        LocaleKeys.features_home_dashboard_duration.tr(
          namedArgs: {
            'hours': '${minutes ~/ 60}',
            'minutes': '${minutes % 60}',
          },
        );

    final steps = day?.steps;
    final goal = state.stepGoal;
    final low = day?.heartLow;
    final high = day?.heartHigh;
    final average = day?.heartAverage;
    final stress = day?.stressAverage;
    final systolic = day?.systolic;
    final diastolic = day?.diastolic;
    final oxygen = day?.oxygen;
    final calories = day?.calories;
    final calorieGoal = state.calorieGoal;
    final distance = day?.distanceMeters;
    final deep = day?.deepMinutes ?? 0;
    final light = day?.lightMinutes ?? 0;
    final rem = day?.remMinutes ?? 0;
    final sleep = day?.sleepMinutes ?? 0;

    final heart = HealthTile(
      identifier: 'dashboard_tile_heart',
      metric: HealthMetric.heart,
      name: LocaleKeys.features_home_dashboard_heart.tr(),
      tint: TintColors.heart,
      value: average == null
          ? none
          : LocaleKeys.features_home_dashboard_bpm.tr(
              namedArgs: {'bpm': '$average'},
            ),
      detail: low == null || high == null
          ? unread
          : LocaleKeys.features_home_dashboard_heartRange.tr(
              namedArgs: {'low': '$low', 'high': '$high'},
            ),
      art: low == null || high == null || average == null
          ? null
          : Padding(
              padding: const EdgeInsets.only(top: 14),
              child: HeartRangeBar(
                low: low,
                high: high,
                average: average,
                color: TintColors.heart,
              ),
            ),
    );
    final burn = HealthTile(
      identifier: 'dashboard_tile_calories',
      metric: HealthMetric.calories,
      name: LocaleKeys.features_home_dashboard_calories.tr(),
      tint: TintColors.calories,
      value: calories == null
          ? none
          : LocaleKeys.features_home_dashboard_kcal.tr(
              namedArgs: {'kcal': '$calories'},
            ),
      detail: calorieGoal != null
          ? LocaleKeys.features_home_dashboard_kcalGoal.tr(
              namedArgs: {'kcal': '$calorieGoal'},
            )
          : distance == null
          ? unread
          : LocaleKeys.features_home_dashboard_distance.tr(
              namedArgs: {
                'km': NumberFormat('0.0', locale).format(distance / 1000),
              },
            ),
      art: calories == null || calorieGoal == null
          ? null
          : Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: GoalRing(
                progress: calories / calorieGoal,
                color: TintColors.calories,
                size: 34,
              ),
            ),
    );

    final previewTag = LocaleKeys.features_home_dashboard_previewTag.tr();
    final estimate = LocaleKeys.features_home_dashboard_estimate.tr();
    final oxygenTile = HealthTile(
      identifier: 'dashboard_tile_oxygen',
      metric: HealthMetric.spo2,
      name: LocaleKeys.features_home_dashboard_bloodOxygen.tr(),
      tint: Spo2Report.color,
      previewTag: previewTag,
      pinArt: true,
      value: oxygen == null
          ? none
          : LocaleKeys.features_home_dashboard_percent.tr(
              namedArgs: {'level': '$oxygen'},
            ),
      detail: oxygen == null ? unread : estimate,
      art: oxygen == null
          ? null
          : MetricMeter(fills: [oxygen / 100], color: Spo2Report.color),
    );
    final pressureTile = HealthTile(
      identifier: 'dashboard_tile_pressure',
      metric: HealthMetric.bp,
      name: LocaleKeys.features_home_dashboard_bloodPressure.tr(),
      tint: BpReport.color,
      previewTag: previewTag,
      pinArt: true,
      value: systolic == null || diastolic == null
          ? none
          : '$systolic/$diastolic',
      detail: systolic == null || diastolic == null
          ? unread
          : LocaleKeys.features_home_dashboard_estimateMmHg.tr(),
      art: systolic == null || diastolic == null
          ? null
          : MetricMeter(
              fills: [systolic / 160, diastolic / 120],
              color: BpReport.color,
            ),
    );
    final stressTile = HealthTile(
      identifier: 'dashboard_tile_stress',
      metric: HealthMetric.stress,
      name: LocaleKeys.features_home_dashboard_stress.tr(),
      tint: StressReport.color,
      previewTag: previewTag,
      value: stress == null
          ? none
          : LocaleKeys.features_home_dashboard_stressOutOf.tr(
              namedArgs: {'score': '$stress'},
            ),
      detail: stress == null
          ? unread
          : stress < 35
          ? LocaleKeys.features_home_dashboard_stressLow.tr()
          : stress < 65
          ? LocaleKeys.features_home_dashboard_stressMid.tr()
          : LocaleKeys.features_home_dashboard_stressHigh.tr(),
      art: stress == null
          ? null
          : MetricMeter(fills: [stress / 100], color: StressReport.color),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          spacing: AppSpacing.sm,
          children: [
            Semantics(
              header: true,
              child: Text(
                LocaleKeys.features_home_dashboard_healthToday.tr(),
                style: theme.textTheme.titleSmall,
              ),
            ),
            Flexible(
              child: Semantics(
                identifier: 'dashboard_synced',
                liveRegion: true,
                child: Text(
                  state.syncedText(
                    now: now,
                    connected: connected,
                    locale: locale,
                  ),
                  key: const Key('dashboard_synced'),
                  textAlign: TextAlign.end,
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontSize: 11.5,
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                    fontVariations: const [FontVariation('wght', 600)],
                  ),
                ),
              ),
            ),
          ],
        ),
        HealthTile(
          identifier: 'dashboard_tile_steps',
          metric: HealthMetric.steps,
          name: LocaleKeys.features_home_dashboard_steps.tr(),
          tint: scheme.primary,
          hero: true,
          value: steps == null ? none : count.format(steps),
          detail: steps == null
              ? unread
              : goal == null
              ? LocaleKeys.features_home_dashboard_noGoal.tr()
              : LocaleKeys.features_home_dashboard_ofGoal.tr(
                  namedArgs: {
                    'percent': '${(steps * 100 / goal).round().clamp(0, 100)}',
                  },
                ),
          ring: steps == null || goal == null
              ? null
              : GoalRing(
                  progress: steps / goal,
                  color: scheme.primary,
                  size: 88,
                ),
        ),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.sm,
            children: [
              Expanded(child: heart),
              Expanded(child: burn),
            ],
          ),
        ),
        HealthTile(
          identifier: 'dashboard_tile_sleep',
          metric: HealthMetric.sleep,
          name: LocaleKeys.features_home_dashboard_sleep.tr(),
          tint: TintColors.sleep,
          value: sleep == 0 ? none : duration(sleep),
          detail: sleep == 0 ? unread : null,
          art: sleep == 0
              ? null
              : SleepStageBar(
                  stages: [
                    (
                      LocaleKeys.features_home_dashboard_deep.tr(
                        namedArgs: {'time': duration(deep)},
                      ),
                      deep,
                      TintColors.deep,
                    ),
                    (
                      LocaleKeys.features_home_dashboard_light.tr(
                        namedArgs: {'time': duration(light)},
                      ),
                      light,
                      TintColors.light,
                    ),
                    (
                      LocaleKeys.features_home_dashboard_rem.tr(
                        namedArgs: {'time': duration(rem)},
                      ),
                      rem,
                      TintColors.rem,
                    ),
                  ],
                ),
        ),
        if (showEstimates) ...[
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.sm,
              children: [
                Expanded(child: oxygenTile),
                Expanded(child: pressureTile),
              ],
            ),
          ),
          stressTile,
        ],
      ],
    );
  }
}
