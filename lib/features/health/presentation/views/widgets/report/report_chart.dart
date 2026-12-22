import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../bloc/health_report_cubit.dart';
import '../../../enums/report_style.dart';
import 'report_legend.dart';
import 'report_plot_painter.dart';

class ReportChart extends StatelessWidget {
  const ReportChart({required this.state, super.key});

  static const double plotHeight = 96;
  static const double plotTop = 18;
  static const double axisWidth = 38;
  static const double axisGap = 6;
  static const Duration barDelay = Duration(milliseconds: 200);
  static const Duration barDraw = Duration(milliseconds: 700);

  final HealthReportState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final locale = Localizations.localeOf(context).toString();
    final report = state.report;
    final days = state.week.reversed.toList();
    final values = [for (final day in days) state.valueOf(day)];
    final seconds = [
      for (final day in days)
        day.day == null ? null : report.secondValue(day: day.day!),
    ];
    final goal = state.goal;
    final shownGoal = report.style == ReportStyle.bars ? goal : null;
    final band = state.band;
    final hasSecond = seconds.any((value) => value != null);
    final (low, high) = report.scale(
      values: [...values.nonNulls, ...seconds.nonNulls],
      goal: shownGoal,
    );
    final grid = [low, (low + high) / 2, high];
    final muted = Color.lerp(scheme.onSurfaceVariant, scheme.surface, 0.08);
    final small = theme.textTheme.labelSmall?.copyWith(color: muted);
    final unread = LocaleKeys.features_health_unread.tr();
    String shown(int index) => switch (values[index]) {
      final value? => report.showDay(
        day: days[index].day!,
        value: value,
        locale: locale,
      ),
      null => unread,
    };
    final summary = [
      for (final (index, day) in days.indexed)
        LocaleKeys.features_health_tip.tr(
          namedArgs: {
            'day': day.label(locale: locale),
            'value': shown(index),
          },
        ),
    ].join(', ');
    final reduced = AppMotion.reduced(context);
    final bars = report.style == ReportStyle.bars;
    final tint = report.tint(scheme: scheme);
    final today = values.last;
    final flagAt = today == null
        ? null
        : shownGoal != null && (shownGoal - today) / (high - low) < 0.22
        ? math.max(today, shownGoal)
        : today;
    final total = barDelay + barDraw;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: plotTop, left: axisWidth),
          child: Semantics(
            identifier: 'health_chart',
            image: true,
            label: summary,
            child: ExcludeSemantics(
              child: SizedBox(
                key: const Key('health_chart'),
                height: plotHeight,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    double top(num value) =>
                        plotHeight * (1 - (value - low) / (high - low));
                    return Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned.fill(
                          child: TweenAnimationBuilder<double>(
                            tween: Tween(
                              begin: reduced || !bars ? 1 : 0,
                              end: 1,
                            ),
                            duration: reduced || !bars ? Duration.zero : total,
                            curve: Interval(
                              barDelay.inMilliseconds / total.inMilliseconds,
                              1,
                              curve: const StepCurve(steps: 12),
                            ),
                            builder: (context, progress, _) => CustomPaint(
                              painter: ReportPlotPainter(
                                style: report.style,
                                values: values,
                                second: hasSecond ? seconds : null,
                                low: low,
                                high: high,
                                grid: grid,
                                goal: shownGoal,
                                band: band,
                                progress: progress,
                                gridColor: scheme.outlineVariant,
                                markColor: tint,
                                fadedColor: tint.withValues(alpha: 0.45),
                                goalColor: scheme.onSurfaceVariant,
                                bandColor: scheme.tertiary.withValues(
                                  alpha: 0.16,
                                ),
                                ringColor: scheme.surface,
                              ),
                            ),
                          ),
                        ),
                        for (final value in grid)
                          Positioned(
                            left: -axisWidth,
                            width: axisWidth - axisGap,
                            top: top(value) - 8,
                            child: Text(
                              report.axis(value: value.round(), locale: locale),
                              textAlign: TextAlign.right,
                              maxLines: 1,
                              softWrap: false,
                              overflow: TextOverflow.visible,
                              style: small,
                            ),
                          ),
                        if (today != null && flagAt != null)
                          Positioned(
                            left: bars
                                ? null
                                : constraints.maxWidth *
                                      (values.length - 0.5) /
                                      values.length,
                            right: bars ? 0 : null,
                            top: top(flagAt) - (bars ? 4 : 10),
                            child: FractionalTranslation(
                              translation: Offset(bars ? 0 : -0.5, -1),
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: scheme.surfaceContainer,
                                  borderRadius: BorderRadius.circular(3),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 3,
                                  ),
                                  child: Text(
                                    shown(values.length - 1),
                                    key: const Key('health_chart_today'),
                                    maxLines: 1,
                                    softWrap: false,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: scheme.onSurface,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: AppSpacing.sm, left: axisWidth),
          child: ExcludeSemantics(
            child: Row(
              children: [
                for (final (index, day) in days.indexed)
                  Expanded(
                    child: Text(
                      switch ((values[index], shownGoal)) {
                        (final value?, final goal?) when value >= goal =>
                          LocaleKeys.features_health_met.tr(
                            namedArgs: {'day': day.short(locale: locale)},
                          ),
                        _ => day.short(locale: locale),
                      },
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      style: small,
                    ),
                  ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: AppSpacing.sm),
          child: KeyedSubtree(
            key: const Key('health_chart_key'),
            child: ReportLegend(state: state),
          ),
        ),
      ],
    );
  }
}
