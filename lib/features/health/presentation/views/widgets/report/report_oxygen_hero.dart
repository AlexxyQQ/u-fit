import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../bloc/health_report_cubit.dart';
import '../../../reports/spo2_report.dart';
import 'report_chip.dart';

class ReportOxygenHero extends StatelessWidget {
  const ReportOxygenHero({
    required this.state,
    required this.oxygen,
    super.key,
  });

  final HealthReportState state;
  final int oxygen;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context).toString();
    final shown = state.report.show(value: oxygen, locale: locale);
    final usual = oxygen >= Spo2Report.usual;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        ReportChip(
          good: usual,
          label: usual
              ? LocaleKeys.features_health_spo2_chipUsual.tr()
              : LocaleKeys.features_health_spo2_chipBelow.tr(),
        ),
        BandScale(
          min: Spo2Report.floor.toDouble(),
          max: 100,
          bands: [
            ScaleBand(
              upTo: Spo2Report.usual.toDouble(),
              color: WatchColors.caution,
              label: LocaleKeys.features_health_spo2_low.tr(),
            ),
            ScaleBand(
              upTo: 100,
              color: scheme.tertiary,
              label: LocaleKeys.features_health_spo2_usual.tr(),
            ),
          ],
          marks: [ScaleMark(value: oxygen.toDouble(), caption: shown)],
          semanticLabel: LocaleKeys.features_health_spo2_scale.tr(
            namedArgs: {'level': '$oxygen'},
          ),
        ),
      ],
    );
  }
}
