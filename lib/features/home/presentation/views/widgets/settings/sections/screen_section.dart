import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../../core/presentation/presentation_exports.dart';
import '../../../../../../../core/services/watch_link/domain/enums/watch_option.dart';
import '../../../../../../watch_settings/presentation/bloc/watch_controls_bloc.dart';
import '../../../../../../watch_settings/presentation/bloc/watch_settings_bloc.dart';
import '../../../../../../watch_settings/presentation/views/widgets/watch_controls/widgets_exports.dart';
import '../widgets_exports.dart';
import 'health_option_switch.dart';

/// Time, units, language and the watch's wake and power rules.
class ScreenSettingsSection extends StatelessWidget {
  const ScreenSettingsSection({super.key});

  // The watch's language numbers for the languages the mockup offers.
  static const _languages = {
    0: 'English',
    1: '中文',
    2: '日本語',
    3: '한국어',
    4: 'Deutsch',
    5: 'Français',
    6: 'Español',
    7: 'العربية',
    8: 'Русский',
    11: 'Italiano',
    12: 'Português',
  };

  static const _seconds = [5, 10, 15, 20, 25, 30];

  // Same defaults as the mockup, shown until the watch reports its own.
  static const _wakeHours = [420, 1320];
  static const _quietHours = [1320, 420];

  static String _clock(int minutes) =>
      '${(minutes ~/ 60).toString().padLeft(2, '0')}:'
      '${(minutes % 60).toString().padLeft(2, '0')}';

  static String _range(List<int> hours) => LocaleKeys
      .features_home_settings_screenSection_range
      .tr(namedArgs: {'from': _clock(hours[0]), 'to': _clock(hours[1])});

  @override
  Widget build(BuildContext context) {
    final locator = context.read<GetIt>();
    return MultiBlocProvider(
      providers: [
        BlocProvider<WatchSettingsBloc>(
          create: (_) =>
              locator<WatchSettingsBloc>()..add(const WatchSettingsStarted()),
        ),
        BlocProvider<WatchControlsBloc>(
          create: (_) =>
              locator<WatchControlsBloc>()..add(const WatchControlsStarted()),
        ),
      ],
      child: Builder(builder: _group),
    );
  }

  Widget _group(BuildContext context) {
    final watch = context.watch<WatchSettingsBloc>().state;
    final controls = context.watch<WatchControlsBloc>().state;
    final settings = context.read<WatchSettingsBloc>();
    final options = context.read<WatchControlsBloc>();
    final canSet = watch.ready && !watch.busy;

    final wakeHours = controls.options[WatchOption.raiseToWakeHours];
    final quietHours = controls.options[WatchOption.doNotDisturb];
    final temperature = controls.options[WatchOption.temperatureUnit];
    final language = watch.language;
    final timeout = watch.displayTime;

    final group = SettingsGroup(
      identifier: 'settings_group_screen',
      title: LocaleKeys.features_home_settings_screen_title.tr(),
      summary: LocaleKeys.features_home_settings_screen_summary.tr(),
      children: [
        SettingsCard(
          children: [
            SettingsSelectRow(
              label: LocaleKeys.features_home_settings_screenSection_timeFormat
                  .tr(),
              trailing: SettingsSegControl<int>(
                identifier: 'settings_time_format',
                options: [
                  (
                    value: 0,
                    label: LocaleKeys
                        .features_home_settings_screenSection_twelveHour
                        .tr(),
                  ),
                  (
                    value: 1,
                    label: LocaleKeys
                        .features_home_settings_screenSection_twentyFourHour
                        .tr(),
                  ),
                ],
                selected: watch.timeFormat ?? 1,
                onChanged: canSet && watch.timeFormat != null
                    ? (value) =>
                          settings.add(WatchSettingsTimeFormatChanged(value))
                    : null,
              ),
            ),
            SettingsSelectRow(
              label: LocaleKeys.features_home_settings_screenSection_units.tr(),
              trailing: SettingsSegControl<int>(
                identifier: 'settings_units',
                options: [
                  (
                    value: 0,
                    label: LocaleKeys
                        .features_home_settings_screenSection_metric
                        .tr(),
                  ),
                  (
                    value: 1,
                    label: LocaleKeys
                        .features_home_settings_screenSection_imperial
                        .tr(),
                  ),
                ],
                selected: watch.units ?? 0,
                onChanged: canSet && watch.units != null
                    ? (value) => settings.add(WatchSettingsUnitsChanged(value))
                    : null,
              ),
            ),
            SettingsSelectRow(
              label: LocaleKeys.features_home_settings_screenSection_temperature
                  .tr(),
              trailing: SettingsSegControl<int>(
                identifier: 'settings_temperature',
                options: [
                  (
                    value: 0,
                    label: LocaleKeys
                        .features_home_settings_screenSection_celsius
                        .tr(),
                  ),
                  (
                    value: 1,
                    label: LocaleKeys
                        .features_home_settings_screenSection_fahrenheit
                        .tr(),
                  ),
                ],
                selected: temperature?.firstOrNull ?? 0,
                onChanged: controls.canAct && temperature != null
                    ? (value) => options.add(
                        WatchControlsOptionChanged(
                          option: WatchOption.temperatureUnit,
                          values: [value],
                        ),
                      )
                    : null,
              ),
            ),
            SettingsPickRow(
              identifier: 'settings_language',
              label: LocaleKeys.features_home_settings_screenSection_language
                  .tr(),
              value: _languages[language?.current] ?? '',
              onTap: canSet && language != null
                  ? () async {
                      final choices = [
                        for (final entry in _languages.entries)
                          if (language.supported.contains(entry.key))
                            (value: entry.key, label: entry.value),
                      ];
                      final picked = await showSettingsPicker<int>(
                        context: context,
                        title: LocaleKeys
                            .features_home_settings_screenSection_language
                            .tr(),
                        options: choices,
                        selected: language.current,
                      );
                      if (picked != null) {
                        settings.add(
                          WatchSettingsLanguageChanged(value: picked),
                        );
                      }
                    }
                  : null,
            ),
            SettingsPickRow(
              identifier: 'settings_timeout',
              label: LocaleKeys.features_home_settings_screenSection_timeout
                  .tr(),
              value: timeout == null ? '' : _secondsLabel(timeout),
              onTap: canSet && timeout != null
                  ? () async {
                      final picked = await showSettingsPicker<int>(
                        context: context,
                        title: LocaleKeys
                            .features_home_settings_screenSection_timeout
                            .tr(),
                        options: [
                          for (final seconds in _seconds)
                            (value: seconds, label: _secondsLabel(seconds)),
                        ],
                        selected: timeout,
                      );
                      if (picked != null) {
                        settings.add(WatchSettingsDisplayTimeChanged(picked));
                      }
                    }
                  : null,
            ),
            OptionSwitchRow(
              identifier: 'settings_wake',
              title: LocaleKeys.features_home_settings_screenSection_raiseToWake
                  .tr(),
              detail: _range(wakeHours ?? _wakeHours),
              option: WatchOption.raiseToWake,
            ),
            OptionSwitchRow(
              identifier: 'settings_dnd',
              title: LocaleKeys
                  .features_home_settings_screenSection_doNotDisturb
                  .tr(),
              detail: _range(quietHours ?? _quietHours),
              option: WatchOption.doNotDisturb,
              // Equal start and end means off on the watch.
              isOn: (values) => values[0] != values[1],
              valuesFor: (_, on) => on ? _quietHours : const [0, 0],
            ),
            OptionSwitchRow(
              identifier: 'settings_saver',
              title: LocaleKeys.features_home_settings_screenSection_powerSaving
                  .tr(),
              option: WatchOption.powerSaving,
            ),
          ],
        ),
      ],
    );
    if (!watch.hasUnsent && !controls.hasUnsent) {
      return group;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.lg,
      children: [
        UnsentSettingsBanner(
          onRetry: () => options.add(const WatchControlsRetried()),
        ),
        group,
      ],
    );
  }

  static String _secondsLabel(int seconds) => LocaleKeys
      .features_home_settings_screenSection_seconds
      .tr(namedArgs: {'seconds': '$seconds'});
}
