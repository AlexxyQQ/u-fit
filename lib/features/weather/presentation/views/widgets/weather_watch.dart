import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../core/presentation/presentation_exports.dart';
import '../../../domain/enums/weather_source.dart';
import '../../bloc/weather_bloc.dart';
import 'dashed_ring_painter.dart';

class WeatherWatch extends StatelessWidget {
  const WeatherWatch({
    required this.state,
    required this.locationOff,
    super.key,
  });

  static const double size = 128;
  static const double rim = 6;

  final WeatherState state;
  final bool locationOff;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final shown = state.sentAt == null ? null : state.weather;
    final ink = shown != null
        ? WatchColors.ink
        : WatchColors.ink.withValues(alpha: 0.6);
    return SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: WatchColors.screen,
          border: shown != null
              ? Border.all(color: WatchColors.rim, width: rim)
              : null,
        ),
        child: CustomPaint(
          painter: shown != null
              ? null
              : const DashedRingPainter(color: WatchColors.rim, width: rim),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 2,
                children: [
                  Icon(
                    shown != null
                        ? Icons.wb_sunny_rounded
                        : locationOff
                        ? Icons.location_off_outlined
                        : Icons.cloud_outlined,
                    size: 30,
                    color: shown != null ? TintColors.weather : ink,
                  ),
                  Text(
                    shown != null
                        ? LocaleKeys.features_weather_temperature.tr(
                            namedArgs: {'temp': '${shown.temperature.round()}'},
                          )
                        : locationOff
                        ? LocaleKeys.features_weather_off.tr()
                        : '—',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: ink,
                      fontSize: 26,
                      height: 1.1,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  if (shown != null)
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 92),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: 3,
                        children: [
                          if (state.sentFrom == WeatherSource.here)
                            Icon(Icons.place_outlined, size: 12, color: ink),
                          Flexible(
                            child: Text(
                              shown.city,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: ink,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
