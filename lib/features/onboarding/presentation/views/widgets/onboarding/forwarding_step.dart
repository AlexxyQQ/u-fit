import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../permission/domain/enums/app_permission.dart';
import '../../../../../permission/presentation/bloc/permission_bloc.dart';
import '../../../../../phone_events/presentation/bloc/phone_events_bloc.dart';
import '../../../../../phone_events/presentation/views/widgets/phone_events/widgets_exports.dart';
import '../../../../domain/enums/onboarding_step.dart';
import '../../../enums/onboarding_step_content.dart';
import 'forwarding_switch.dart';
import 'step_card.dart';
import 'step_layout.dart';

class ForwardingStep extends StatelessWidget {
  const ForwardingStep({super.key});

  @override
  Widget build(BuildContext context) {
    final events = context.watch<PhoneEventsBloc>().state;
    final permissions = context.watch<PermissionBloc>().state;
    final settings = events.settings;
    final bloc = context.read<PhoneEventsBloc>();
    return StepLayout(
      headline: OnboardingStep.forwarding.headline,
      children: [
        NotifyHero(
          messages:
              settings.forwardNotifications && events.hasNotificationAccess,
          calls:
              settings.forwardCalls &&
              permissions.isGranted(AppPermission.phone),
          senderOnly: settings.hideMessageText,
        ),
        StepCard(
          child: Column(
            children: [
              ForwardingSwitch(
                identifier: 'onboarding_forward_notifications_switch',
                title: LocaleKeys.features_phoneEvents_forwardNotifications
                    .tr(),
                semanticLabel: LocaleKeys
                    .features_phoneEvents_forwardNotificationsLabel
                    .tr(),
                icon: Icons.chat_bubble_outline_rounded,
                tint: Theme.of(context).colorScheme.secondary,
                value: settings.forwardNotifications,
                granted: events.hasNotificationAccess,
                missing: LocaleKeys.features_onboarding_forwarding_needsAccess
                    .tr(),
                onChanged: (value) => bloc.add(
                  PhoneEventsSettingsChanged(forwardNotifications: value),
                ),
                onAsk: () => bloc.add(const PhoneEventsAccessRequested()),
              ),
              ForwardingSwitch(
                identifier: 'onboarding_forward_calls_switch',
                title: LocaleKeys.features_phoneEvents_forwardCalls.tr(),
                semanticLabel: LocaleKeys.features_phoneEvents_forwardCallsLabel
                    .tr(),
                icon: Icons.call_outlined,
                tint: Theme.of(context).colorScheme.tertiary,
                value: settings.forwardCalls,
                granted: permissions.isGranted(AppPermission.phone),
                missing: LocaleKeys.features_onboarding_forwarding_needsPhone
                    .tr(),
                onChanged: (value) =>
                    bloc.add(PhoneEventsSettingsChanged(forwardCalls: value)),
                onAsk: () => context.read<PermissionBloc>().add(
                  permissions.requestEventFor(permission: AppPermission.phone),
                ),
              ),
              ForwardingSwitch(
                identifier: 'onboarding_hide_text_switch',
                title: LocaleKeys.features_phoneEvents_hideMessageText.tr(),
                semanticLabel: LocaleKeys
                    .features_phoneEvents_hideMessageTextLabel
                    .tr(),
                icon: Icons.person_outline_rounded,
                tint: Theme.of(context).colorScheme.primary,
                value: settings.hideMessageText,
                onChanged: (value) => bloc.add(
                  PhoneEventsSettingsChanged(hideMessageText: value),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
