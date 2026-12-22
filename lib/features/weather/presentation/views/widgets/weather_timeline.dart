import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../core/presentation/presentation_exports.dart';
import '../../../domain/enums/weather_interval.dart';
import '../../bloc/weather_bloc.dart';

class WeatherTimeline extends StatelessWidget {
  const WeatherTimeline({required this.state, required this.ready, super.key});

  static const double dot = 12;

  final WeatherState state;
  final bool ready;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = scheme.onSurfaceVariant;
    final small = theme.textTheme.labelSmall?.copyWith(
      color: muted,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final times = state.auto
        ? state.timeline(now: DateTime.now())
        : const <String>[];
    return Semantics(
      identifier: 'weather_note',
      container: true,
      label: state.noteText,
      excludeSemantics: true,
      child: times.isEmpty
          ? IconNote(
              icon: state.auto ? Icons.route_outlined : Icons.schedule_rounded,
              text:
                  (state.auto && state.interval == WeatherInterval.move
                          ? LocaleKeys.features_weather_everyDistance
                          : LocaleKeys.features_weather_manual)
                      .tr(),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.sm,
              children: [
                Opacity(
                  opacity: ready ? 1 : 0.5,
                  child: Row(
                    children: [
                      for (final (index, time) in times.indexed)
                        Expanded(
                          child: Column(
                            spacing: AppSpacing.xs,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: index == 0
                                        ? const SizedBox.shrink()
                                        : DashedLine(color: muted),
                                  ),
                                  Container(
                                    width: dot,
                                    height: dot,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: index == 0 ? scheme.primary : null,
                                      border: Border.all(
                                        color: scheme.primary,
                                        width: 2,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: index == times.length - 1
                                        ? const SizedBox.shrink()
                                        : DashedLine(color: muted),
                                  ),
                                ],
                              ),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(time, style: small),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                if (state.interval.frequent)
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: TagPill(
                      icon: Icons.battery_alert_outlined,
                      label: LocaleKeys.features_weather_moreBattery.tr(),
                    ),
                  ),
              ],
            ),
    );
  }
}
