import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../../../watch_connection/presentation/bloc/watch_connection_bloc.dart';
import '../../../bloc/watch_dashboard_cubit.dart';
import 'battery_ring.dart';
import 'glance_pill.dart';
import 'signal_bars.dart';

class GlanceBar extends StatelessWidget {
  const GlanceBar({required this.connection, required this.syncing, super.key});

  final WatchConnectionState connection;
  final bool syncing;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ready = connection.isReady;
    final battery = ready ? connection.session.battery : null;
    final syncIcon = GlyphIcon(
      glyph: Glyphs.sync,
      color: scheme.primary,
      size: 20,
      stroke: 2.4,
    );
    final pills = [
      GlancePill(
        identifier: 'dashboard_battery',
        icon: BatteryRing(level: (battery ?? 0) / 100),
        value: battery == null
            ? LocaleKeys.features_home_dashboard_none.tr()
            : LocaleKeys.features_home_dashboard_percent.tr(
                namedArgs: {'level': '$battery'},
              ),
        label: LocaleKeys.features_home_dashboard_battery.tr(),
      ),
      GlancePill(
        identifier: 'dashboard_connection',
        live: true,
        icon: SignalBars(
          lit: ready ? 3 : (connection.isBusy ? 1 : 0),
          color: scheme.tertiary,
        ),
        value:
            (ready
                    ? LocaleKeys.features_home_dashboard_link_on
                    : connection.isBusy
                    ? LocaleKeys.features_home_dashboard_link_busy
                    : connection.remembered != null
                    ? LocaleKeys.features_home_dashboard_link_off
                    : LocaleKeys.features_home_dashboard_link_unpaired)
                .tr(),
        label: LocaleKeys.features_home_dashboard_watch.tr(),
      ),
      GlancePill(
        identifier: 'dashboard_sync_button',
        icon: syncing ? StepSpin(child: syncIcon) : syncIcon,
        value: LocaleKeys.features_home_dashboard_sync.tr(),
        label:
            (syncing
                    ? LocaleKeys.features_home_dashboard_syncing
                    : LocaleKeys.features_home_dashboard_autoSync)
                .tr(),
        enabled: ready,
        onTap: ready && !syncing
            ? () {
                FeedbackScope.cue(context, cue: FeedbackCue.detent);
                unawaited(context.read<WatchDashboardCubit>().sync());
              }
            : null,
      ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) =>
          constraints.maxWidth < MediaQuery.textScalerOf(context).scale(300)
          ? Column(spacing: 6, children: pills)
          : Row(
              spacing: 6,
              children: [for (final pill in pills) Expanded(child: pill)],
            ),
    );
  }
}
