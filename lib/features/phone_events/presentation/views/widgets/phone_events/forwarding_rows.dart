import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../onboarding/presentation/views/widgets/onboarding/forwarding_switch.dart';
import '../../../../../permission/domain/enums/app_permission.dart';
import '../../../../../permission/presentation/bloc/permission_bloc.dart';
import '../../../bloc/phone_events_bloc.dart';
import 'list_card.dart';

class ForwardingRows extends StatelessWidget {
  const ForwardingRows({required this.state, super.key});

  final PhoneEventsState state;

  @override
  Widget build(BuildContext context) {
    final permissions = context.watch<PermissionBloc>().state;
    final settings = state.settings;
    final bloc = context.read<PhoneEventsBloc>();
    return ListCard(
      children: [
        ForwardingSwitch(
          identifier: 'phone_events_forward_notifications_switch',
          title: LocaleKeys.features_phoneEvents_forwardNotifications.tr(),
          semanticLabel: LocaleKeys
              .features_phoneEvents_forwardNotificationsLabel
              .tr(),
          icon: Icons.chat_bubble_outline_rounded,
          tint: Theme.of(context).colorScheme.secondary,
          value: settings.forwardNotifications,
          granted: state.hasNotificationAccess,
          missing: LocaleKeys.features_phoneEvents_needsAccess.tr(),
          onChanged: (value) =>
              bloc.add(PhoneEventsSettingsChanged(forwardNotifications: value)),
          onAsk: () => bloc.add(const PhoneEventsAccessRequested()),
        ),
        ForwardingSwitch(
          identifier: 'phone_events_forward_calls_switch',
          title: LocaleKeys.features_phoneEvents_forwardCalls.tr(),
          semanticLabel: LocaleKeys.features_phoneEvents_forwardCallsLabel.tr(),
          icon: Icons.call_outlined,
          tint: Theme.of(context).colorScheme.tertiary,
          value: settings.forwardCalls,
          granted: permissions.isGranted(AppPermission.phone),
          missing: LocaleKeys.features_phoneEvents_needsPhone.tr(),
          onChanged: (value) =>
              bloc.add(PhoneEventsSettingsChanged(forwardCalls: value)),
          onAsk: () => context.read<PermissionBloc>().add(
            permissions.requestEventFor(permission: AppPermission.phone),
          ),
        ),
        ForwardingSwitch(
          identifier: 'phone_events_hide_text_switch',
          title: LocaleKeys.features_phoneEvents_hideMessageText.tr(),
          semanticLabel: LocaleKeys.features_phoneEvents_hideMessageTextLabel
              .tr(),
          icon: Icons.person_outline_rounded,
          tint: Theme.of(context).colorScheme.primary,
          value: settings.hideMessageText,
          onChanged: (value) =>
              bloc.add(PhoneEventsSettingsChanged(hideMessageText: value)),
        ),
      ],
    );
  }
}
