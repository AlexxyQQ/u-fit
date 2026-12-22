import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../../../app_settings/presentation/bloc/theme_cubit.dart';
import '../../../../../permission/domain/enums/app_permission.dart';
import '../../../../../permission/presentation/bloc/permission_bloc.dart';
import '../../../../../watch_connection/presentation/bloc/watch_connection_bloc.dart';
import '../../../../../watch_faces/presentation/rendering/starter_face_renderer.dart';
import '../../../../domain/enums/onboarding_step.dart';
import '../../../bloc/onboarding_cubit.dart';

class OnboardingFooter extends StatelessWidget {
  const OnboardingFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<OnboardingCubit>().state;
    final watch = context.watch<WatchConnectionBloc>().state;
    final cubit = context.read<OnboardingCubit>();
    final needsWatch = state.step == OnboardingStep.watch && !watch.isReady;
    final accent = Color(context.watch<ThemeCubit>().state.seed);
    final style = Theme.of(context).textTheme.titleLarge!;
    final progress = state.faceProgress;
    void finish() => unawaited(
      cubit.finish(
        watchReady: watch.isReady,
        watchPaired: watch.remembered != null,
        renderFace: () => StarterFaceRenderer.render(
          face: state.face,
          accent: accent,
          style: style,
        ),
      ),
    );

    final (String label, VoidCallback? onPressed) = switch (state.step) {
      OnboardingStep.watch when needsWatch && watch.isBusy => (
        watch.statusTitle,
        null,
      ),
      OnboardingStep.watch when needsWatch && watch.isScanning => (
        LocaleKeys.features_watchConnection_scanning.tr(),
        null,
      ),
      OnboardingStep.watch when needsWatch => (
        LocaleKeys.features_watchConnection_scan.tr(),
        () {
          final permissions = context.read<PermissionBloc>();
          permissions.add(
            permissions.state.requestEventFor(
              permission: AppPermission.bluetooth,
            ),
          );
        },
      ),
      OnboardingStep.review when progress != null => (
        LocaleKeys.features_onboarding_face_sending.tr(
          namedArgs: {'percent': '${(progress * 100).round()}'},
        ),
        null,
      ),
      OnboardingStep.review => (
        state.faceFailed
            ? LocaleKeys.common_words_retry.tr()
            : LocaleKeys.features_onboarding_finish.tr(),
        state.isFinishing ? null : finish,
      ),
      _ => (
        state.fromReview
            ? LocaleKeys.features_onboarding_backToReview.tr()
            : state.step == OnboardingStep.face
            ? LocaleKeys.features_onboarding_face_use.tr()
            : LocaleKeys.common_words_continue.tr(),
        cubit.next,
      ),
    };

    final (String, VoidCallback)? secondary = needsWatch
        ? (
            state.fromReview
                ? LocaleKeys.features_onboarding_backToReview.tr()
                : LocaleKeys.features_onboarding_skip.tr(),
            cubit.next,
          )
        : state.fromReview || state.isFirst || state.isFinishing
        ? null
        : state.faceFailed && state.step == OnboardingStep.review
        ? (
            LocaleKeys.features_onboarding_face_skip.tr(),
            () => unawaited(
              cubit.finish(
                watchReady: watch.isReady,
                watchPaired: watch.remembered != null,
              ),
            ),
          )
        : (LocaleKeys.features_onboarding_back.tr(), cubit.back);

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.md,
        AppSpacing.xl,
        AppSpacing.lg,
      ),
      child: Row(
        spacing: AppSpacing.sm,
        children: [
          if (secondary != null)
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.sizeOf(context).width * 0.4,
              ),
              child: Semantics(
                identifier: 'onboarding_secondary_button',
                child: OutlinedButton(
                  key: const Key('onboarding_secondary_button'),
                  onPressed: secondary.$2,
                  child: Text(secondary.$1, textAlign: TextAlign.center),
                ),
              ),
            ),
          Expanded(
            child: RaisedButton(
              identifier: 'onboarding_primary_button',
              label: label,
              onPressed: onPressed,
            ),
          ),
        ],
      ),
    );
  }
}
