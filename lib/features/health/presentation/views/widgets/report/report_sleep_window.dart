import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../core/presentation/presentation_exports.dart';

/// Bedtime at the left end of the night and waking at the right end, under the stage bar.
class ReportSleepWindow extends StatelessWidget {
  const ReportSleepWindow({
    required this.bedtime,
    required this.wake,
    required this.locale,
    super.key,
  });

  /// Minutes after midnight; null when the watch has not sent the times yet.
  final int? bedtime;
  final int? wake;
  final String locale;

  String _clock({required int? minutes}) => minutes == null
      ? LocaleKeys.features_health_none.tr()
      : DateFormat.jm(
          locale,
        ).format(DateTime(2000, 1, 1, minutes ~/ 60, minutes % 60));

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final unknown = bedtime == null && wake == null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _End(
                glyph: Glyphs.moon,
                time: _clock(minutes: bedtime),
                label: LocaleKeys.features_health_sleep_bedtime.tr(),
                alignment: CrossAxisAlignment.start,
              ),
            ),
            Expanded(
              child: _End(
                glyph: Glyphs.clock,
                time: _clock(minutes: wake),
                label: LocaleKeys.features_health_sleep_wake.tr(),
                alignment: CrossAxisAlignment.end,
              ),
            ),
          ],
        ),
        if (unknown)
          Text(
            LocaleKeys.features_health_sleep_timesHint.tr(),
            style: theme.textTheme.labelSmall?.copyWith(
              fontSize: 11,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}

class _End extends StatelessWidget {
  const _End({
    required this.glyph,
    required this.time,
    required this.label,
    required this.alignment,
  });

  final String glyph;
  final String time;
  final String label;
  final CrossAxisAlignment alignment;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: alignment,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [
              GlyphIcon(glyph: glyph, color: TintColors.sleep, size: 16),
              Text(
                time,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontSize: 14,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              fontSize: 11,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
