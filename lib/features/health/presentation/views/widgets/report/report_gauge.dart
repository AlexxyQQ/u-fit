import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../enums/stress_level.dart';
import 'report_gauge_painter.dart';
import 'report_today_value.dart';

class ReportGauge extends StatelessWidget {
  const ReportGauge({required this.score, super.key});

  static const double width = 248;
  static const List<(int, int)> spans = [(0, 34), (36, 64), (66, 100)];

  final int score;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final locale = Localizations.localeOf(context).toString();
    final level = StressLevel.of(score: score);
    return Center(
      child: Semantics(
        label: LocaleKeys.features_health_stress_gauge.tr(
          namedArgs: {
            'score': NumberFormat.decimalPattern(locale).format(score),
            'level': level.label.toLowerCase(),
          },
        ),
        image: true,
        excludeSemantics: true,
        child: SizedBox(
          width: width,
          height: width * ReportGaugePainter.height / ReportGaugePainter.width,
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  key: const Key('health_gauge'),
                  painter: ReportGaugePainter(
                    score: score,
                    arcs: [
                      for (final (index, (from, to)) in spans.indexed)
                        (
                          from,
                          to,
                          StressLevel.values[index].color(scheme: scheme),
                        ),
                    ],
                    needle: scheme.onSurface,
                    rim: scheme.surfaceContainer,
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ReportTodayValue(
                      text: NumberFormat.decimalPattern(locale).format(score),
                    ),
                    Text(
                      LocaleKeys.features_health_stress_ofHundred.tr(),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
