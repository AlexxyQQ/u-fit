import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../core/presentation/presentation_exports.dart';
import '../../bloc/weather_bloc.dart';
import 'weather_watch.dart';

class WeatherCard extends StatelessWidget {
  const WeatherCard({
    required this.state,
    required this.ready,
    required this.locationOff,
    super.key,
  });

  final WeatherState state;
  final bool ready;
  final bool locationOff;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final at = state.sentAt;
    final weather = state.weather;
    final today = weather?.days.firstOrNull;
    final label =
        '${state.nameText(locationOff: locationOff)}. '
                '${state.lineText(locationOff: locationOff)} '
                '${state.whenText(ready: ready)}'
            .trim();
    return Card(
      margin: EdgeInsets.zero,
      child: Semantics(
        identifier: 'weather_result',
        container: true,
        liveRegion: true,
        label: label,
        excludeSemantics: true,
        child: Padding(
          key: const Key('weather_result'),
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            spacing: 14,
            children: [
              WeatherWatch(state: state, locationOff: locationOff),
              Expanded(
                child: at != null && weather != null
                    ? StatStrip(
                        columns: 1,
                        items: [
                          StatItem(
                            icon: Icons.calendar_today_outlined,
                            tint: scheme.secondary,
                            value: LocaleKeys.features_weather_range.tr(
                              namedArgs: {
                                'low': '${today?.low.round() ?? '–'}',
                                'high': '${today?.high.round() ?? '–'}',
                              },
                            ),
                            label: LocaleKeys.features_weather_todayLabel.tr(),
                          ),
                          StatItem(
                            icon: Icons.schedule_rounded,
                            tint: scheme.primary,
                            value: DateFormat.Hm().format(at),
                            label: LocaleKeys.features_weather_sentLabel.tr(),
                          ),
                        ],
                      )
                    : Text(
                        (locationOff
                                ? LocaleKeys.features_weather_locationOffTitle
                                : LocaleKeys.features_weather_notSentTitle)
                            .tr(),
                        style: theme.textTheme.titleSmall,
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
