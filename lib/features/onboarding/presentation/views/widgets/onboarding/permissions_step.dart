import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../../../permission/presentation/bloc/permission_bloc.dart';
import '../../../../../phone_events/presentation/bloc/phone_events_bloc.dart';
import '../../../../../phone_events/presentation/enums/permission_checklist_item.dart';
import '../../../../domain/enums/onboarding_step.dart';
import '../../../enums/onboarding_step_content.dart';
import 'permission_tile.dart';
import 'step_layout.dart';

class PermissionsStep extends StatelessWidget {
  const PermissionsStep({super.key});

  static const int _columns = 2;

  @override
  Widget build(BuildContext context) {
    final permissions = context.watch<PermissionBloc>().state;
    final hasAccess = context.select<PhoneEventsBloc, bool>(
      (bloc) => bloc.state.hasNotificationAccess,
    );
    return StepLayout(
      headline: OnboardingStep.permissions.headline,
      tag: LocaleKeys.features_onboarding_permissions_optional.tr(),
      children: [
        Column(
          spacing: AppSpacing.sm,
          children: [
            for (
              var first = 0;
              first < PermissionChecklistItem.available.length;
              first += _columns
            )
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.sm,
                  children: [
                    for (final item
                        in PermissionChecklistItem.available
                            .skip(first)
                            .take(_columns))
                      Expanded(
                        child: PermissionTile(
                          item: item,
                          granted: item.isGranted(
                            permissions: permissions,
                            hasNotificationAccess: hasAccess,
                          ),
                          onAllow: () {
                            final permission = item.permission;
                            if (permission == null) {
                              context.read<PhoneEventsBloc>().add(
                                const PhoneEventsAccessRequested(),
                              );
                              return;
                            }
                            context.read<PermissionBloc>().add(
                              permissions.requestEventFor(
                                permission: permission,
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.xs,
          children: [
            IconNote(
              icon: Icons.location_on_outlined,
              text: LocaleKeys.features_onboarding_permissions_locationNote
                  .tr(),
            ),
            IconNote(
              icon: Icons.watch_outlined,
              text: LocaleKeys.features_onboarding_permissions_watchNote.tr(),
            ),
          ],
        ),
      ],
    );
  }
}
