import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../../../permission/domain/enums/app_permission.dart';
import '../../../../../permission/presentation/bloc/permission_bloc.dart';
import '../../../../../phone_events/presentation/bloc/phone_events_bloc.dart';
import '../../../../../phone_events/presentation/enums/permission_checklist_item.dart';
import '../../../../../watch_connection/presentation/bloc/watch_connection_bloc.dart';
import '../../../../domain/enums/onboarding_step.dart';

class ReviewArt extends StatelessWidget {
  const ReviewArt({required this.step, super.key});

  final OnboardingStep step;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    switch (step) {
      case OnboardingStep.watch:
        final ready = context.watch<WatchConnectionBloc>().state.isReady;
        return IconBadge(
          icon: Icons.watch_outlined,
          tint: ready ? scheme.tertiary : scheme.onSurfaceVariant,
        );
      case OnboardingStep.permissions:
        final permissions = context.watch<PermissionBloc>().state;
        final access = context
            .watch<PhoneEventsBloc>()
            .state
            .hasNotificationAccess;
        return Wrap(
          spacing: AppSpacing.xs,
          children: [
            for (final granted in PermissionChecklistItem.available.map(
              (item) => item.isGranted(
                permissions: permissions,
                hasNotificationAccess: access,
              ),
            ))
              Icon(
                granted ? Icons.circle : Icons.circle_outlined,
                size: 11,
                color: granted ? scheme.tertiary : scheme.onSurfaceVariant,
              ),
          ],
        );
      case OnboardingStep.forwarding:
        final events = context.watch<PhoneEventsBloc>().state;
        final phone = context.watch<PermissionBloc>().state.isGranted(
          AppPermission.phone,
        );
        return Row(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.md,
          children: [
            for (final (icon, tint, on) in [
              (
                Icons.chat_bubble_outline_rounded,
                scheme.secondary,
                events.settings.forwardNotifications &&
                    events.hasNotificationAccess,
              ),
              (
                Icons.call_outlined,
                scheme.tertiary,
                events.settings.forwardCalls && phone,
              ),
            ])
              Stack(
                clipBehavior: Clip.none,
                children: [
                  IconBadge(icon: icon, tint: tint),
                  Positioned(right: -5, bottom: -3, child: ToggleMark(on: on)),
                ],
              ),
          ],
        );
      case OnboardingStep.about:
        return IconBadge(
          icon: Icons.person_outline_rounded,
          tint: scheme.secondary,
        );
      case OnboardingStep.face:
      case OnboardingStep.review:
        return IconBadge(icon: Icons.watch_outlined, tint: scheme.primary);
    }
  }
}
