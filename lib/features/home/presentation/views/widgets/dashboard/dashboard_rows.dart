import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../../../phone_events/presentation/bloc/phone_events_bloc.dart';
import '../../../../../weather/presentation/bloc/weather_bloc.dart';
import '../../../bloc/watch_dashboard_cubit.dart';
import '../../../enums/dashboard_link.dart';
import 'dashboard_row.dart';

class DashboardRows extends StatelessWidget {
  const DashboardRows({required this.ready, super.key});

  final bool ready;

  @override
  Widget build(BuildContext context) {
    final weather = context.select<WeatherBloc, String?>((bloc) {
      final sent = bloc.state.weather;
      if (bloc.state.isPausedForSafety) {
        return LocaleKeys.features_home_dashboard_weatherHeld.tr();
      }
      return bloc.state.sent == true && sent != null
          ? LocaleKeys.features_home_dashboard_weatherSent.tr(
              namedArgs: {
                'city': sent.city,
                'temp': '${sent.temperature.round()}',
              },
            )
          : null;
    });
    final forwarding = context.select<PhoneEventsBloc, String>(
      (bloc) => bloc.state.forwardingSummary(canForwardCalls: true),
    );
    final links = [
      (DashboardLink.phoneEvents, forwarding, TintColors.notify, Glyphs.bell),
      (
        DashboardLink.weather,
        weather ?? LocaleKeys.features_home_dashboard_weatherNone.tr(),
        TintColors.weather,
        Glyphs.sun,
      ),
      (
        DashboardLink.camera,
        LocaleKeys.features_home_dashboard_camera.tr(),
        TintColors.camera,
        Glyphs.camera,
      ),
    ];
    final hairline = Divider(
      height: 1,
      color: Theme.of(context).colorScheme.outlineVariant,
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
          children: [
            DashboardRow(
              identifier: 'dashboard_find_watch',
              glyph: Glyphs.find,
              tint: TintColors.find,
              title: LocaleKeys.features_home_dashboard_find.tr(),
              subtitle: LocaleKeys.features_home_dashboard_findDetail.tr(),
              chevron: false,
              onTap: ready
                  ? () {
                      FeedbackScope.cue(context, cue: FeedbackCue.chime);
                      unawaited(context.read<WatchDashboardCubit>().find());
                    }
                  : null,
            ),
            for (final (index, (link, detail, tint, glyph))
                in links.indexed) ...[
              hairline,
              DashboardRow(
                identifier: link.identifier,
                glyph: glyph,
                last: index == links.length - 1,
                tint: tint,
                title: link.title,
                subtitle: detail,
                onTap: () => unawaited(context.router.push(link.route)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
