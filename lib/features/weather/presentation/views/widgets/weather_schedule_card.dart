import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../core/presentation/presentation_exports.dart';
import '../../bloc/weather_bloc.dart';
import '../../enums/weather_interval_text.dart';
import 'weather_timeline.dart';

class WeatherScheduleCard extends StatelessWidget {
  const WeatherScheduleCard({
    required this.state,
    required this.ready,
    super.key,
  });

  final WeatherState state;
  final bool ready;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bloc = context.read<WeatherBloc>();
    final stops = state.stops;
    final at = stops.indexOf(state.interval);
    final label = theme.textTheme.bodyMedium?.copyWith(
      fontSize: 13,
      fontWeight: FontWeight.w600,
    );
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: 6,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MergeSemantics(
              child: InkWell(
                onTap: () =>
                    bloc.add(WeatherScheduleChanged(auto: !state.auto)),
                child: Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.md, bottom: 2),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          LocaleKeys.features_weather_autoShort.tr(),
                          semanticsLabel: LocaleKeys.features_weather_auto.tr(),
                          style: label,
                        ),
                      ),
                      Semantics(
                        identifier: 'weather_auto_switch',
                        child: Transform.scale(
                          scale: 0.8,
                          child: Switch(
                            key: const Key('weather_auto_switch'),
                            value: state.auto,
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                            activeTrackColor: TintColors.toggleOn,
                            inactiveTrackColor: TintColors.toggleOff,
                            thumbColor: const WidgetStatePropertyAll(
                              TintColors.toggleThumb,
                            ),
                            trackOutlineColor: const WidgetStatePropertyAll(
                              Colors.transparent,
                            ),
                            thumbIcon: const WidgetStatePropertyAll(Icon(null)),
                            onChanged: (on) {
                              FeedbackScope.cue(
                                context,
                                cue: FeedbackCue.detent,
                              );
                              bloc.add(WeatherScheduleChanged(auto: on));
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Divider(height: 1, color: scheme.outlineVariant),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 10,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          LocaleKeys.features_weather_update.tr(),
                          style: label,
                        ),
                      ),
                      Flexible(
                        child: Text(
                          state.everyText,
                          key: const Key('weather_every_value'),
                          textAlign: TextAlign.end,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: scheme.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Opacity(
                    opacity: state.auto ? 1 : 0.4,
                    child: SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        disabledActiveTrackColor: scheme.primary,
                        disabledInactiveTrackColor: scheme.outlineVariant,
                      ),
                      child: Semantics(
                        identifier: 'weather_every_slider',
                        label: LocaleKeys.features_weather_update.tr(),
                        child: Slider(
                          key: const Key('weather_every_slider'),
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.xs,
                          ),
                          value: (at < 0 ? stops.length - 1 : at).toDouble(),
                          max: (stops.length - 1).toDouble(),
                          divisions: stops.length - 1,
                          semanticFormatterCallback: (value) =>
                              stops[value.round()].label,
                          onChanged: state.auto
                              ? (value) {
                                  final picked = stops[value.round()];
                                  if (picked != state.interval) {
                                    FeedbackScope.cue(
                                      context,
                                      cue: FeedbackCue.detent,
                                    );
                                    bloc.add(
                                      WeatherScheduleChanged(interval: picked),
                                    );
                                  }
                                }
                              : null,
                        ),
                      ),
                    ),
                  ),
                  ExcludeSemantics(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        for (final stop in stops)
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                stop.tick,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Divider(height: 1, color: scheme.outlineVariant),
                  WeatherTimeline(
                    key: const Key('weather_note'),
                    state: state,
                    ready: ready,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
