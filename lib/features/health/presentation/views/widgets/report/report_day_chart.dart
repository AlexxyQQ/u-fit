import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../../../../core/services/watch_link/domain/entities/health_records.dart';
import '../../../bloc/health_report_cubit.dart';
import 'report_chart.dart';
import 'report_day_plot_painter.dart';
import 'report_legend.dart';

class ReportDayChart extends StatelessWidget {
  const ReportDayChart({required this.state, super.key});

  static const int dotLimit = 48;
  static const int minutesPerDay = 24 * 60;
  static const List<int> labelHours = [0, 6, 12, 18];
  static const double flagEdge = 0.8;

  final HealthReportState state;

  @override
  Widget build(BuildContext context) {
    final report = state.report;
    final day = state.week.first.day;
    final readings = day == null
        ? const <SpotReading>[]
        : report.readings(day: day);
    if (readings.isEmpty) {
      return const SizedBox.shrink();
    }
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final locale = Localizations.localeOf(context).toString();
    final values = [for (final reading in readings) reading.value];
    final hasSecond = readings.any((reading) => reading.second > 0);
    final seconds = hasSecond
        ? [for (final reading in readings) reading.second]
        : null;
    final shares = [
      for (final reading in readings)
        (reading.time.hour * 60 + reading.time.minute) / minutesPerDay,
    ];
    final band = state.band;
    final (low, high) = report.scale(
      values: [...values, ...?seconds?.where((value) => value > 0)],
    );
    final grid = [low, (low + high) / 2, high];
    final muted = Color.lerp(scheme.onSurfaceVariant, scheme.surface, 0.08);
    final small = theme.textTheme.labelSmall?.copyWith(color: muted);
    final tint = report.tint(scheme: scheme);
    final count = readings.length;
    final countText = NumberFormat.decimalPattern(locale).format(count);
    final latest = report.show(value: values.last, locale: locale);
    final summary = LocaleKeys.features_health_dayChart_summary.tr(
      namedArgs: {
        'count': countText,
        'low': report.show(value: values.reduce(math.min), locale: locale),
        'high': report.show(value: values.reduce(math.max), locale: locale),
        'latest': latest,
      },
    );
    final flagShare = shares.last;
    final flagValue = values.last;
    final anchoredRight = flagShare > flagEdge;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                LocaleKeys.features_health_today.tr(),
                style: theme.textTheme.titleSmall,
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(
                top: ReportChart.plotTop,
                left: ReportChart.axisWidth,
              ),
              child: Semantics(
                identifier: 'health_day_chart',
                image: true,
                label: summary,
                child: ExcludeSemantics(
                  child: SizedBox(
                    key: const Key('health_day_chart'),
                    height: ReportChart.plotHeight,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        double top(num value) =>
                            ReportChart.plotHeight *
                            (1 - (value - low) / (high - low));
                        return Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Positioned.fill(
                              child: CustomPaint(
                                painter: ReportDayPlotPainter(
                                  shares: shares,
                                  values: values,
                                  second: seconds,
                                  low: low,
                                  high: high,
                                  grid: grid,
                                  band: band,
                                  showDots: count <= dotLimit,
                                  gridColor: scheme.outlineVariant,
                                  markColor: tint,
                                  seriesColor: scheme.onSurfaceVariant,
                                  bandColor: scheme.tertiary.withValues(
                                    alpha: 0.16,
                                  ),
                                  ringColor: scheme.surface,
                                ),
                              ),
                            ),
                            for (final value in grid)
                              Positioned(
                                left: -ReportChart.axisWidth,
                                width:
                                    ReportChart.axisWidth - ReportChart.axisGap,
                                top: top(value) - 8,
                                child: Text(
                                  report.axis(
                                    value: value.round(),
                                    locale: locale,
                                  ),
                                  textAlign: TextAlign.right,
                                  maxLines: 1,
                                  softWrap: false,
                                  overflow: TextOverflow.visible,
                                  style: small,
                                ),
                              ),
                            Positioned(
                              left: anchoredRight
                                  ? null
                                  : constraints.maxWidth * flagShare,
                              right: anchoredRight ? 0 : null,
                              top: top(flagValue) - 10,
                              child: FractionalTranslation(
                                translation: Offset(
                                  anchoredRight ? 0 : -0.5,
                                  -1,
                                ),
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
                                      latest,
                                      key: const Key('health_day_chart_latest'),
                                      maxLines: 1,
                                      softWrap: false,
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(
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
              padding: const EdgeInsets.only(
                top: AppSpacing.sm,
                left: ReportChart.axisWidth,
              ),
              child: ExcludeSemantics(
                child: Row(
                  children: [
                    for (final hour in labelHours)
                      Expanded(
                        child: Text(
                          DateFormat.Hm(
                            locale,
                          ).format(DateTime(2000, 1, 1, hour)),
                          maxLines: 1,
                          softWrap: false,
                          overflow: TextOverflow.visible,
                          style: small,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.sm),
              child: Text(
                LocaleKeys.features_health_dayChart_readings.tr(
                  namedArgs: {'count': countText},
                ),
                key: const Key('health_day_chart_count'),
                style: small,
              ),
            ),
            if (band != null || report.seriesNames(locale: locale) != null)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.sm),
                child: ReportLegend(state: state),
              ),
          ],
        ),
      ),
    );
  }
}
