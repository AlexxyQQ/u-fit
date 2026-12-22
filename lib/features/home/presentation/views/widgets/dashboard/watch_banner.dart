import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../../../watch_connection/presentation/bloc/watch_connection_bloc.dart';
import '../../../enums/dashboard_link.dart';
import 'dashed_outline_painter.dart';

class WatchBanner extends StatelessWidget {
  const WatchBanner({required this.state, this.offline, super.key});

  final WatchConnectionState state;
  final String? offline;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final remembered = state.remembered;
    final reconnect = state.canReconnect && remembered != null;
    final identifier = reconnect
        ? 'dashboard_reconnect_button'
        : DashboardLink.watchConnection.identifier;
    return Semantics(
      container: true,
      liveRegion: true,
      child: CustomPaint(
        foregroundPainter: DashedOutlinePainter(
          color: theme.colorScheme.outline,
          radius: AppRadius.md,
        ),
        child: Material(
          color: theme.colorScheme.surfaceContainer,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: 10,
            ),
            child: Row(
              spacing: 10,
              children: [
                Expanded(
                  child: Text(
                    remembered == null
                        ? LocaleKeys.features_home_dashboard_banner_none.tr()
                        : '${LocaleKeys.features_home_dashboard_banner_offline.tr()} '
                              '${offline ?? LocaleKeys.features_home_dashboard_banner_offlineNote.tr()}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                ),
                Semantics(
                  identifier: identifier,
                  button: true,
                  child: OutlinedButton(
                    key: Key(identifier),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 36),
                      padding: const EdgeInsets.symmetric(horizontal: 13),
                      textStyle: theme.textTheme.labelMedium?.copyWith(
                        fontSize: 11.5,
                      ),
                    ),
                    onPressed: state.isBusy
                        ? null
                        : reconnect
                        ? () => context.read<WatchConnectionBloc>().add(
                            WatchConnectRequested(
                              id: remembered.id,
                              name: remembered.name,
                            ),
                          )
                        : () => unawaited(
                            context.router.push(
                              DashboardLink.watchConnection.route,
                            ),
                          ),
                    child: Text(
                      (reconnect
                              ? LocaleKeys
                                    .features_home_dashboard_banner_reconnect
                              : LocaleKeys.features_home_dashboard_banner_setUp)
                          .tr(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
