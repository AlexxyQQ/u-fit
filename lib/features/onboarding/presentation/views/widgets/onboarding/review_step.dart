import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../../../permission/domain/enums/app_permission.dart';
import '../../../../../permission/presentation/bloc/permission_bloc.dart';
import '../../../../../phone_events/presentation/bloc/phone_events_bloc.dart';
import '../../../../../phone_events/presentation/enums/permission_checklist_item.dart';
import '../../../../../watch_connection/presentation/bloc/watch_connection_bloc.dart';
import '../../../../domain/enums/onboarding_step.dart';
import '../../../bloc/onboarding_cubit.dart';
import '../../../enums/onboarding_step_content.dart';
import 'review_art.dart';
import 'step_layout.dart';
import 'summary_card.dart';
import 'watch_hero.dart';

class ReviewStep extends StatelessWidget {
  const ReviewStep({super.key});

  static const double _minHero = 80;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<OnboardingCubit>().state;
    final watch = context.watch<WatchConnectionBloc>().state;
    final events = context.watch<PhoneEventsBloc>().state;
    final permissions = context.watch<PermissionBloc>().state;
    final allowed = PermissionChecklistItem.available
        .where(
          (item) => item.isGranted(
            permissions: permissions,
            hasNotificationAccess: events.hasNotificationAccess,
          ),
        )
        .length;
    final cards = [
      for (final step in state.steps)
        if (step != OnboardingStep.review)
          SummaryCard(
            identifier: 'onboarding_review_${step.name}',
            label: step.label,
            value: switch (step) {
              OnboardingStep.watch =>
                watch.isReady
                    ? watch.linkedName ?? watch.statusTitle
                    : watch.remembered?.name ??
                          LocaleKeys.features_onboarding_review_noWatch.tr(),
              OnboardingStep.permissions =>
                LocaleKeys.features_onboarding_review_allowed.tr(
                  namedArgs: {
                    'count': '$allowed',
                    'total': '${PermissionChecklistItem.available.length}',
                  },
                ),
              OnboardingStep.forwarding => events.forwardingSummary(
                canForwardCalls: permissions.isGranted(AppPermission.phone),
              ),
              OnboardingStep.about => state.bodySummary,
              OnboardingStep.face => state.face.title,
              OnboardingStep.review => step.headline,
            },
            art: ReviewArt(step: step),
            direction: step == OnboardingStep.watch
                ? Axis.horizontal
                : Axis.vertical,
            onTap: () => context.read<OnboardingCubit>().edit(step: step),
          ),
    ];
    return StepLayout(
      headline: watch.isReady
          ? OnboardingStep.review.headline
          : LocaleKeys.features_onboarding_review_almost.tr(),
      children: [
        Expanded(
          child: SizedBox(
            height: _minHero,
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: WatchHero(size: 190, dimmed: !watch.isReady),
              ),
            ),
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.sm,
          children: [
            cards.first,
            for (var i = 1; i < cards.length; i += 2)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.sm,
                  children: [
                    for (final card in cards.skip(i).take(2))
                      Expanded(child: card),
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
              icon: Icons.lock_outline_rounded,
              text: LocaleKeys.features_onboarding_review_healthLocal.tr(),
            ),
            IconNote(
              icon: Icons.location_on_outlined,
              text: LocaleKeys.features_onboarding_review_weatherOnline.tr(),
            ),
          ],
        ),
      ],
    );
  }
}
