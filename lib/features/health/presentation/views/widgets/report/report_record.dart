import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../bloc/health_report_cubit.dart';
import '../../../reports/report_day.dart';
import 'report_day_picture.dart';
import 'report_record_actions.dart';
import 'report_stat_grid.dart';

class ReportRecord extends StatelessWidget {
  const ReportRecord({
    required this.state,
    required this.record,
    required this.open,
    required this.onToggle,
    required this.onEdit,
    required this.onDeleteMetric,
    required this.onDeleteDay,
    super.key,
  });

  final HealthReportState state;
  final ReportDay record;
  final bool open;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDeleteMetric;
  final VoidCallback onDeleteDay;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final locale = Localizations.localeOf(context).toString();
    final identifier = 'health_record_${record.ago}';
    final value = state.valueOf(record);
    final day = value == null ? null : record.day;
    final goal = state.goal;
    final met = value != null && goal != null && value >= goal;
    final shown = day == null || value == null
        ? LocaleKeys.features_health_none.tr()
        : state.report.rowText(day: day, value: value, locale: locale);
    final spoken = day == null || value == null
        ? LocaleKeys.features_health_unread.tr()
        : state.report.showDay(day: day, value: value, locale: locale);
    final label =
        (met
                ? LocaleKeys.features_health_tipMet
                : LocaleKeys.features_health_tip)
            .tr(
              namedArgs: {
                'day': record.label(locale: locale),
                'value': spoken,
              },
            );
    final strong = theme.textTheme.bodyMedium?.copyWith(
      fontSize: 13,
      fontWeight: FontWeight.w700,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          identifier: identifier,
          button: day != null,
          expanded: day == null ? null : open,
          label: label,
          excludeSemantics: true,
          onTap: day == null ? null : onToggle,
          child: InkWell(
            key: Key(identifier),
            onTap: day == null ? null : onToggle,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  spacing: AppSpacing.sm,
                  children: [
                    SizedBox(
                      width: 40,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          record.ago == 0
                              ? LocaleKeys.features_health_today.tr()
                              : record.short(locale: locale),
                          style: strong,
                        ),
                      ),
                    ),
                    Expanded(
                      child: day == null || value == null
                          ? const SizedBox.shrink()
                          : ReportDayPicture(
                              state: state,
                              day: day,
                              value: value,
                            ),
                    ),
                    SizedBox(
                      width: 14,
                      child: met
                          ? Icon(
                              Icons.check_rounded,
                              key: Key('${identifier}_met'),
                              size: 14,
                              color: scheme.tertiary,
                            )
                          : null,
                    ),
                    SizedBox(
                      width: 62,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(shown, style: strong),
                      ),
                    ),
                    SizedBox(
                      width: 8,
                      height: 16,
                      child: day == null
                          ? null
                          : OverflowBox(
                              maxWidth: 16,
                              child: AnimatedRotation(
                                turns: open ? 0.25 : 0,
                                duration: AppMotion.reduced(context)
                                    ? Duration.zero
                                    : const Duration(milliseconds: 160),
                                curve: Curves.ease,
                                child: Icon(
                                  Icons.chevron_right_rounded,
                                  size: 16,
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (open && day != null)
          Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.xs,
              children: [
                ReportStatGrid(
                  key: Key('${identifier}_breakdown'),
                  background: scheme.surfaceContainerHighest,
                  items: state.report.breakdown(
                    day: day,
                    goal: goal,
                    locale: locale,
                    scheme: scheme,
                  ),
                ),
                ReportRecordActions(
                  identifier: identifier,
                  metric: state.report.title,
                  onEdit: onEdit,
                  onDeleteMetric: onDeleteMetric,
                  onDeleteDay: onDeleteDay,
                ),
              ],
            ),
          ),
      ],
    );
  }
}
