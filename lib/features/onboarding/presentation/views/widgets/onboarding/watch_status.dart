import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../../../watch_connection/presentation/bloc/watch_connection_bloc.dart';
import 'setup_chip.dart';
import 'watch_status_card.dart';

class WatchStatus extends StatelessWidget {
  const WatchStatus({required this.state, super.key});

  final WatchConnectionState state;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Localizations.localeOf(context);
    final idle =
        state.canConnect &&
        !state.isScanning &&
        state.compatibleWatches.isEmpty &&
        state.linkedName == null;
    return Semantics(
      key: const Key('onboarding_watch_status'),
      container: true,
      liveRegion: true,
      explicitChildNodes: idle,
      label: idle ? state.statusTitle : null,
      child: idle
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.sm,
              children: [
                Expanded(
                  child: SetupChip(
                    icon: Icons.battery_charging_full_rounded,
                    tint: scheme.tertiary,
                    label: LocaleKeys.features_onboarding_watch_charged.tr(),
                  ),
                ),
                Expanded(
                  child: SetupChip(
                    icon: Icons.bluetooth_rounded,
                    tint: scheme.secondary,
                    label: LocaleKeys.features_onboarding_watch_bluetoothOn
                        .tr(),
                  ),
                ),
                Expanded(
                  child: SetupChip(
                    icon: Icons.watch_outlined,
                    tint: scheme.primary,
                    label: LocaleKeys.features_onboarding_watch_nearby.tr(),
                  ),
                ),
              ],
            )
          : WatchStatusCard(state: state),
    );
  }
}
