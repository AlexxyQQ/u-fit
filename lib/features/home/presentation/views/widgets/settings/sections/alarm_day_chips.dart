import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../../config/constants/gen/locale_keys.g.dart';

const _dayLabels = [
  LocaleKeys.features_home_alarmsSection_days_mon,
  LocaleKeys.features_home_alarmsSection_days_tue,
  LocaleKeys.features_home_alarmsSection_days_wed,
  LocaleKeys.features_home_alarmsSection_days_thu,
  LocaleKeys.features_home_alarmsSection_days_fri,
  LocaleKeys.features_home_alarmsSection_days_sat,
  LocaleKeys.features_home_alarmsSection_days_sun,
];

/// The watch counts days from Sunday, the mockup lists them from Monday.
int dayBit(int index) => 1 << ((index + 1) % 7);

/// Mon..Sun chips over a weekday mask whose lowest bit is Sunday.
class SettingsDayChips extends StatelessWidget {
  const SettingsDayChips({
    required this.identifier,
    required this.mask,
    required this.onChanged,
    this.gap = 6,
    super.key,
  });

  final String identifier;
  final int mask;
  final ValueChanged<int>? onChanged;

  /// `.day-chips` 6, `.app-dialog .day-chips` 4.
  final double gap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      spacing: gap,
      children: [
        for (var i = 0; i < 7; i++)
          Expanded(
            child: Builder(
              builder: (context) {
                final on = mask & dayBit(i) != 0;
                return Semantics(
                  identifier: '${identifier}_day_$i',
                  button: true,
                  selected: on,
                  child: Material(
                    color: on
                        ? scheme.onSurface
                        : scheme.surfaceContainerHighest,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: scheme.outlineVariant),
                    ),
                    child: InkWell(
                      key: Key('${identifier}_day_$i'),
                      borderRadius: BorderRadius.circular(12),
                      onTap: onChanged == null
                          ? null
                          : () => onChanged!(mask ^ dayBit(i)),
                      child: SizedBox(
                        height: 44,
                        child: Center(
                          child: Text(
                            _dayLabels[i].tr(),
                            maxLines: 1,
                            style: Theme.of(context).textTheme.labelMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: on
                                      ? scheme.surface
                                      : scheme.onSurfaceVariant,
                                ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

/// Summary line under an alarm time, as the mockup words it.
String alarmRepeatText(int mask) {
  const weekdays = 0x3e;
  const weekend = 0x41;
  return switch (mask) {
    0 => LocaleKeys.features_home_alarmsSection_once.tr(),
    0x7f => LocaleKeys.features_home_alarmsSection_everyDay.tr(),
    weekdays => LocaleKeys.features_home_alarmsSection_weekdays.tr(),
    weekend => LocaleKeys.features_home_alarmsSection_weekend.tr(),
    _ => [
      for (var i = 0; i < 7; i++)
        if (mask & dayBit(i) != 0) _dayLabels[i].tr(),
    ].join(', '),
  };
}
