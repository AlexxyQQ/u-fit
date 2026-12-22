import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../config/constants/paths/app_path.dart';
import '../../../../../core/presentation/presentation_exports.dart';
import '../../../../watch_connection/presentation/bloc/watch_connection_bloc.dart';
import '../../bloc/live_workout_cubit.dart';
import '../widgets/workout/widgets_exports.dart';

@RoutePage()
class LiveWorkoutScreen extends StatelessWidget implements AutoRouteWrapper {
  const LiveWorkoutScreen({super.key});

  static const double gap = 16;

  @override
  Widget wrappedRoute(BuildContext context) => BlocProvider<LiveWorkoutCubit>(
    create: (_) {
      final cubit = context.read<GetIt>()<LiveWorkoutCubit>();
      unawaited(cubit.start());
      return cubit;
    },
    child: this,
  );

  @override
  Widget build(BuildContext context) {
    Localizations.localeOf(context);
    final watchReady = context.select(
      (WatchConnectionBloc bloc) => bloc.state.isReady,
    );
    return Scaffold(
      body: AppContent(
        child: MultiBlocListener(
          listeners: [
            BlocListener<LiveWorkoutCubit, LiveWorkoutState>(
              listenWhen: (previous, current) =>
                  previous.finished == null && current.finished != null,
              listener: (context, state) {
                final workout = state.finished;
                if (workout == null) {
                  return;
                }
                FeedbackScope.cue(context, cue: FeedbackCue.chime);
                ModalService.showToast(
                  context: context,
                  message: LocaleKeys.features_exercise_toast_finished.tr(),
                );
                unawaited(
                  context.router.replacePath(
                    AppPaths.exerciseWorkoutPath(workout.id),
                  ),
                );
              },
            ),
            BlocListener<LiveWorkoutCubit, LiveWorkoutState>(
              listenWhen: (previous, current) =>
                  previous.failure != current.failure &&
                  current.failure != null,
              listener: (context, state) => ModalService.showToast(
                context: context,
                message: state.failureText ?? '',
                tone: StatusTone.error,
              ),
            ),
            BlocListener<LiveWorkoutCubit, LiveWorkoutState>(
              listenWhen: (previous, current) =>
                  !previous.ended && current.ended,
              listener: (context, state) =>
                  unawaited(context.router.maybePop()),
            ),
          ],
          child: BlocBuilder<LiveWorkoutCubit, LiveWorkoutState>(
            builder: (context, state) {
              if (state.live == null) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  AppSpacing.lg,
                  AppSpacing.xl,
                  AppSpacing.xl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: gap,
                  children: [
                    Expanded(
                      child: CustomScrollView(
                        slivers: [
                          SliverFillRemaining(
                            hasScrollBody: false,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              spacing: gap,
                              children: [
                                LiveWorkoutHead(state: state),
                                Expanded(
                                  child: LiveWorkoutBody(
                                    state: state,
                                    watchReady: watchReady,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    LiveButtonPair(
                      pauseLabel: state.actionLabel,
                      busy: state.finishing,
                      onFinish: () {
                        if (!state.canFinish) {
                          ModalService.showToast(
                            context: context,
                            message: LocaleKeys.features_exercise_toast_tooShort
                                .tr(),
                          );
                          return;
                        }
                        unawaited(context.read<LiveWorkoutCubit>().finish());
                      },
                      onPause: () => unawaited(
                        context.read<LiveWorkoutCubit>().togglePause(),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
