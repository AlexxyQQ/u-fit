import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../../core/services/watch_link/domain/enums/watch_option.dart';
import '../../../../../../watch_settings/presentation/bloc/watch_controls_bloc.dart';
import '../widgets_exports.dart';
import 'health_option_switch.dart';

/// Automatic heart rate, stress tracking and the watch's reminders.
class HealthSettingsSection extends StatelessWidget {
  const HealthSettingsSection({super.key});

  static const _defaultHighHeartRate = 140;

  // 5-minute units; the watch only keeps these codes and zeroes the rest.
  static final _intervals = [
    (value: 0, label: LocaleKeys.features_home_settings_healthSection_off),
    (value: 1, label: LocaleKeys.features_home_settings_healthSection_minutes5),
    (
      value: 2,
      label: LocaleKeys.features_home_settings_healthSection_minutes10,
    ),
    (
      value: 4,
      label: LocaleKeys.features_home_settings_healthSection_minutes20,
    ),
    (
      value: 6,
      label: LocaleKeys.features_home_settings_healthSection_minutes30,
    ),
  ];

  static String _hour(int hour) => '${hour.toString().padLeft(2, '0')}:00';

  @override
  Widget build(BuildContext context) => BlocProvider<WatchControlsBloc>(
    create: (_) =>
        context.read<GetIt>()<WatchControlsBloc>()
          ..add(const WatchControlsStarted()),
    child: Builder(builder: _group),
  );

  Widget _group(BuildContext context) {
    final state = context.watch<WatchControlsBloc>().state;
    final bloc = context.read<WatchControlsBloc>();
    final interval = state.options[WatchOption.heartRateInterval]?.firstOrNull;
    final labels = [
      for (final option in _intervals)
        (value: option.value, label: option.label.tr()),
    ];
    final bpm =
        state.options[WatchOption.maxHeartRate]?.elementAtOrNull(1) ??
        _defaultHighHeartRate;
    // Interval, steps, start hour, end hour; the mockup's defaults until read.
    final move =
        state.options[WatchOption.sedentaryDetails] ?? const [60, 0, 9, 18];
    final cups = state.options[WatchOption.drinkWater]?.elementAtOrNull(2) ?? 8;

    return SettingsGroup(
      identifier: 'settings_group_health',
      title: LocaleKeys.features_home_settings_health_title.tr(),
      summary: LocaleKeys.features_home_settings_health_summary.tr(),
      children: [
        SettingsCard(
          children: [
            SettingsPickRow(
              identifier: 'settings_auto_hr',
              label: LocaleKeys.features_home_settings_healthSection_autoHr
                  .tr(),
              value:
                  [
                    for (final option in labels)
                      if (option.value == interval) option.label,
                  ].firstOrNull ??
                  '',
              onTap: state.canAct && interval != null
                  ? () async {
                      final picked = await showSettingsPicker<int>(
                        context: context,
                        title: LocaleKeys
                            .features_home_settings_healthSection_autoHr
                            .tr(),
                        options: labels,
                        selected: interval,
                      );
                      if (picked != null) {
                        bloc.add(
                          WatchControlsOptionChanged(
                            option: WatchOption.heartRateInterval,
                            values: [picked],
                          ),
                        );
                      }
                    }
                  : null,
            ),
            OptionSwitchRow(
              identifier: 'settings_stress',
              title: LocaleKeys.features_home_settings_healthSection_stress
                  .tr(),
              option: WatchOption.stressMonitoring,
            ),
            OptionSwitchRow(
              identifier: 'settings_high_hr',
              title: LocaleKeys.features_home_settings_healthSection_highHr
                  .tr(),
              detail: LocaleKeys
                  .features_home_settings_healthSection_highHrDetail
                  .tr(namedArgs: {'bpm': '$bpm'}),
              option: WatchOption.maxHeartRate,
            ),
            OptionSwitchRow(
              identifier: 'settings_move',
              title: LocaleKeys.features_home_settings_healthSection_move.tr(),
              detail: LocaleKeys.features_home_settings_healthSection_moveDetail
                  .tr(
                    namedArgs: {
                      'minutes': '${move[0]}',
                      'from': _hour(move[2]),
                      'to': _hour(move[3]),
                    },
                  ),
              option: WatchOption.sedentary,
            ),
            OptionSwitchRow(
              identifier: 'settings_water',
              title: LocaleKeys.features_home_settings_healthSection_water.tr(),
              detail: LocaleKeys
                  .features_home_settings_healthSection_waterDetail
                  .tr(namedArgs: {'cups': '$cups'}),
              option: WatchOption.drinkWater,
            ),
            OptionSwitchRow(
              identifier: 'settings_cycle',
              title: LocaleKeys.features_home_settings_healthSection_cycle.tr(),
              detail: LocaleKeys
                  .features_home_settings_healthSection_cycleDetail
                  .tr(),
              option: WatchOption.cycleReminders,
              // Bits 0-3 are the four reminders; all on is 15.
              valuesFor: (current, on) => [on ? 15 : 0, ...current.skip(1)],
            ),
          ],
        ),
        if (interval != null && interval > 0)
          SettingsFootNote(
            LocaleKeys.features_home_settings_healthSection_autoHrNote.tr(),
          ),
      ],
    );
  }
}
