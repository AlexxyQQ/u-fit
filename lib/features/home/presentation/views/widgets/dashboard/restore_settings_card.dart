import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../bloc/watch_dashboard_cubit.dart';

/// Offered when the watch no longer holds settings saved on the phone.
class RestoreSettingsCard extends StatelessWidget {
  const RestoreSettingsCard({required this.count, super.key});

  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cubit = context.read<WatchDashboardCubit>();
    return Semantics(
      container: true,
      liveRegion: true,
      identifier: 'dashboard_restore_card',
      child: Material(
        color: theme.colorScheme.surfaceContainer,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          side: BorderSide(
            color: theme.colorScheme.primary.withValues(alpha: 0.4),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.xs,
            children: [
              Text(
                LocaleKeys.features_home_dashboard_restoreTitle.tr(),
                style: theme.textTheme.titleSmall,
              ),
              Text(
                LocaleKeys.features_home_dashboard_restoreBody.tr(
                  namedArgs: {'count': '$count'},
                ),
                style: theme.textTheme.bodySmall,
              ),
              Wrap(
                spacing: AppSpacing.sm,
                children: [
                  FilledButton(
                    key: const Key('dashboard_restore_send'),
                    onPressed: () => unawaited(cubit.restoreSettings()),
                    child: Text(
                      LocaleKeys.features_home_dashboard_restoreSend.tr(),
                    ),
                  ),
                  TextButton(
                    key: const Key('dashboard_restore_keep'),
                    onPressed: () => unawaited(cubit.keepSettings()),
                    child: Text(
                      LocaleKeys.features_home_dashboard_restoreKeep.tr(),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
