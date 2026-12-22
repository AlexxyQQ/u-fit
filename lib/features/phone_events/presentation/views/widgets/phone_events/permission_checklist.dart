import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../../../permission/presentation/bloc/permission_bloc.dart';
import '../../../bloc/phone_events_bloc.dart';
import '../../../enums/permission_checklist_item.dart';
import 'all_allowed_row.dart';
import 'list_card.dart';

class PermissionChecklist extends StatelessWidget {
  const PermissionChecklist({required this.hasNotificationAccess, super.key});

  final bool hasNotificationAccess;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<PermissionBloc>().state;
    final missing = PermissionChecklistItem.available.any(
      (item) => !item.isGranted(
        permissions: state,
        hasNotificationAccess: hasNotificationAccess,
      ),
    );
    if (!missing) {
      return const ListCard(children: [AllAllowedRow()]);
    }
    return ListCard(
      children: [
        for (final item in PermissionChecklistItem.available)
          PermissionRow(
            identifier: 'phone_events_grant_${item.name}_button',
            icon: item.icon,
            title: item.title,
            message: item.message,
            granted: item.isGranted(
              permissions: state,
              hasNotificationAccess: hasNotificationAccess,
            ),
            allowLabel: LocaleKeys.features_phoneEvents_grant.tr(),
            grantedLabel: LocaleKeys.features_phoneEvents_allowed.tr(),
            onAllow: () {
              FeedbackScope.cue(context, cue: FeedbackCue.detent);
              final permission = item.permission;
              if (permission == null) {
                context.read<PhoneEventsBloc>().add(
                  const PhoneEventsAccessRequested(),
                );
                return;
              }
              context.read<PermissionBloc>().add(
                state.requestEventFor(permission: permission),
              );
            },
          ),
      ],
    );
  }
}
