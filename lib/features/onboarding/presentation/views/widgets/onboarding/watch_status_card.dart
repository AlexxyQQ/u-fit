import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../../../watch_connection/presentation/bloc/watch_connection_bloc.dart';
import 'step_card.dart';

class WatchStatusCard extends StatelessWidget {
  const WatchStatusCard({required this.state, super.key});

  final WatchConnectionState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final ready = state.isReady;
    final battery = ready ? state.session.battery : null;
    return StepCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      child: Row(
        spacing: AppSpacing.md,
        children: [
          IconBadge(
            icon: ready ? Icons.check_rounded : state.statusIcon,
            tint: ready ? scheme.tertiary : scheme.primary,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ready
                      ? state.linkedName ?? state.statusTitle
                      : state.statusTitle,
                  style: theme.textTheme.titleSmall,
                ),
                Text(
                  ready ? state.statusTitle : state.setupDetails,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: ready ? scheme.tertiary : scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (battery != null)
            Semantics(
              label: LocaleKeys.features_watchConnection_battery.tr(
                namedArgs: {'level': '$battery'},
              ),
              excludeSemantics: true,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: AppSpacing.xs,
                children: [
                  Icon(
                    Icons.battery_std_rounded,
                    size: 18,
                    color: scheme.tertiary,
                  ),
                  Text('$battery%', style: theme.textTheme.labelLarge),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
