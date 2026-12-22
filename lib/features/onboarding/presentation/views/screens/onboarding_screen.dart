import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../../../../app/router/app_router.gr.dart';
import '../../../../../core/presentation/presentation_exports.dart';
import '../../../../permission/domain/enums/app_permission.dart';
import '../../../../permission/presentation/bloc/permission_bloc.dart';
import '../../../../phone_events/presentation/bloc/phone_events_bloc.dart';
import '../../../../phone_events/presentation/enums/permission_checklist_item.dart';
import '../../../../watch_connection/presentation/bloc/watch_connection_bloc.dart';
import '../../../domain/enums/onboarding_step.dart';
import '../../bloc/onboarding_cubit.dart';
import '../../enums/onboarding_outcome.dart';
import '../widgets/onboarding/widgets_exports.dart';

@RoutePage()
class OnboardingScreen extends StatefulWidget implements AutoRouteWrapper {
  const OnboardingScreen({super.key});

  static const Duration celebration = Duration(seconds: 2);

  @override
  Widget wrappedRoute(BuildContext context) {
    final services = context.read<GetIt>();
    return MultiBlocProvider(
      providers: [
        BlocProvider<PermissionBloc>(create: (_) => services<PermissionBloc>()),
        BlocProvider<OnboardingCubit>(
          create: (_) {
            final cubit = services<OnboardingCubit>();
            unawaited(cubit.loadProfile());
            return cubit;
          },
        ),
      ],
      child: this,
    );
  }

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late final AppLifecycleListener _lifecycle;
  late final WatchConnectionBloc _watch;
  OnboardingOutcome? _celebrating;

  @override
  void initState() {
    super.initState();
    _watch = context.read<WatchConnectionBloc>();
    _lifecycle = AppLifecycleListener(onResume: _refreshPermissions);
    _refreshPermissions();
    if (_watch.state.isReady) {
      unawaited(context.read<OnboardingCubit>().loadStepGoal());
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _watch.add(const WatchScanStopped());
    super.dispose();
  }

  void _refreshPermissions() {
    context.read<PhoneEventsBloc>().add(const PhoneEventsAccessChecked());
    final permissions = context.read<PermissionBloc>();
    for (final item in PermissionChecklistItem.available) {
      final permission = item.permission;
      if (permission != null) {
        permissions.add(PermissionChecked(permission));
      }
    }
  }

  void _showMessage(String message) => ModalService.showToast(
    context: context,
    message: message,
    tone: StatusTone.error,
  );

  Future<void> _finish(OnboardingOutcome outcome) async {
    final router = context.router;
    if (outcome.celebrates) {
      FeedbackScope.cue(context, cue: FeedbackCue.chime);
      if (!AppMotion.reduced(context)) {
        setState(() => _celebrating = outcome);
        await Future<void>.delayed(OnboardingScreen.celebration);
        if (!mounted) {
          return;
        }
      }
    }
    ModalService.showToast(
      context: context,
      message: outcome.message,
      tone: outcome.tone,
    );
    unawaited(router.replace(const HomeRoute()));
  }

  @override
  Widget build(BuildContext context) {
    Localizations.localeOf(context);
    return MultiBlocListener(
      listeners: [
        BlocListener<PermissionBloc, PermissionState>(
          listenWhen: (previous, current) =>
              previous.isRequesting(AppPermission.bluetooth) &&
              !current.isRequesting(AppPermission.bluetooth) &&
              current.isGranted(AppPermission.bluetooth),
          listener: (context, state) {
            if (context.read<OnboardingCubit>().state.step ==
                OnboardingStep.watch) {
              _watch.add(const WatchScanStarted());
            }
          },
        ),
        BlocListener<WatchConnectionBloc, WatchConnectionState>(
          listenWhen: (previous, current) =>
              !previous.isReady && current.isReady,
          listener: (context, state) =>
              unawaited(context.read<OnboardingCubit>().loadStepGoal()),
        ),
        BlocListener<WatchConnectionBloc, WatchConnectionState>(
          listenWhen: (previous, current) =>
              current.failure != null && previous.failure != current.failure,
          listener: (context, state) => _showMessage(state.errorMessage!),
        ),
        BlocListener<PhoneEventsBloc, PhoneEventsState>(
          listenWhen: (previous, current) =>
              current.failure != null && previous.failure != current.failure,
          listener: (context, state) => _showMessage(state.errorMessage!),
        ),
        BlocListener<OnboardingCubit, OnboardingState>(
          listenWhen: (previous, current) =>
              current.failure != null && previous.failure != current.failure,
          listener: (context, state) => _showMessage(state.errorMessage!),
        ),
        BlocListener<OnboardingCubit, OnboardingState>(
          listenWhen: (previous, current) =>
              previous.step == OnboardingStep.watch &&
              current.step != OnboardingStep.watch,
          listener: (context, state) => _watch.add(const WatchScanStopped()),
        ),
        BlocListener<OnboardingCubit, OnboardingState>(
          listenWhen: (previous, current) =>
              previous.outcome == null && current.outcome != null,
          listener: (context, state) => unawaited(_finish(state.outcome!)),
        ),
      ],
      child: BlocBuilder<OnboardingCubit, OnboardingState>(
        buildWhen: (previous, current) =>
            previous.index != current.index ||
            previous.fromReview != current.fromReview,
        builder: (context, state) => PopScope(
          canPop: state.isFirst && !state.fromReview,
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop) {
              context.read<OnboardingCubit>().back();
            }
          },
          child: Scaffold(
            body: _celebrating != null
                ? SetupDone(title: _celebrating!.message)
                : AppContent(
                    maxWidth: 560,
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(
                            top: AppSpacing.md,
                            bottom: AppSpacing.sm,
                          ),
                          child: ProgressDots(
                            count: state.steps.length,
                            current: state.index,
                          ),
                        ),
                        Expanded(
                          child: AnimatedSwitcher(
                            duration: AppMotion.reduced(context)
                                ? Duration.zero
                                : AppMotion.fast,
                            child: KeyedSubtree(
                              key: ValueKey(state.step),
                              child: switch (state.step) {
                                OnboardingStep.watch => const WatchStep(),
                                OnboardingStep.permissions =>
                                  const PermissionsStep(),
                                OnboardingStep.forwarding =>
                                  const ForwardingStep(),
                                OnboardingStep.about => const AboutStep(),
                                OnboardingStep.face => const FaceStep(),
                                OnboardingStep.review => const ReviewStep(),
                              },
                            ),
                          ),
                        ),
                        const OnboardingFooter(),
                      ],
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
