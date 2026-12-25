import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../config/constants/paths/app_path.dart';
import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../../../home/presentation/views/widgets/home/widgets_exports.dart';
import '../../../../domain/entities/workout.dart';
import '../../../../domain/enums/distance_unit.dart';
import '../../../bloc/exercise_bloc.dart';
import '../../../enums/exercise_status.dart';
import '../workout/workout_dialogs.dart';
import 'exercise_failure_view.dart';
import 'exercise_history_head.dart';
import 'exercise_session_banner.dart';
import 'exercise_start_card.dart';
import 'workout_list.dart';

class ExerciseTabBody extends StatelessWidget {
  const ExerciseTabBody({super.key});

  Future<void> _edit(
    BuildContext context, {
    required Workout workout,
    required DistanceUnit unit,
  }) async {
    final bloc = context.read<ExerciseBloc>();
    final edited = await WorkoutDialogs.edit(
      context: context,
      workout: workout,
      unit: unit,
    );
    if (edited != null) {
      bloc.add(ExerciseWorkoutEdited(edited));
    }
  }

  Future<void> _delete(BuildContext context, {required Workout workout}) async {
    final bloc = context.read<ExerciseBloc>();
    if (await WorkoutDialogs.confirmDelete(
      context: context,
      workout: workout,
    )) {
      bloc.add(ExerciseWorkoutDeleted(workout.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    Localizations.localeOf(context);
    return AppContent(
      child: BlocConsumer<ExerciseBloc, ExerciseState>(
        listenWhen: (previous, current) =>
            (current.notice != null && previous.notice != current.notice) ||
            (previous.starting &&
                !current.starting &&
                (current.live != null || current.failure != null)),
        listener: (context, state) {
          final notice = state.notice;
          if (notice != null) {
            ModalService.showToast(
              context: context,
              message: notice.message,
              tone: notice.tone,
            );
          } else if (state.live != null) {
            FeedbackScope.cue(context, cue: FeedbackCue.chime);
            unawaited(context.router.pushPath(AppPaths.exerciseLive));
          } else if (state.failure != null) {
            ModalService.showToast(
              context: context,
              message:
                  state.failureText ??
                  LocaleKeys.features_exercise_errors_startFailed.tr(),
              tone: StatusTone.error,
            );
          }
        },
        builder: (context, state) {
          final bloc = context.read<ExerciseBloc>();
          return ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.lg,
              AppSpacing.xl,
              TabDock.clearance,
            ),
            children: [
              PageHead(
                identifier: 'exercise_title',
                kicker: LocaleKeys.features_home_tabs_exercise_kicker.tr(),
                title: LocaleKeys.features_home_tabs_exercise_title.tr(),
              ),
              const SizedBox(height: AppSpacing.lg),
              switch (state.status) {
                ExerciseStatus.loading => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.xxl),
                    child: CircularProgressIndicator(
                      semanticsLabel: LocaleKeys
                          .features_home_tabs_exercise_title
                          .tr(),
                    ),
                  ),
                ),
                ExerciseStatus.failure => ExerciseFailureView(
                  message:
                      state.failureText ??
                      LocaleKeys.features_exercise_history_loadFailed.tr(),
                  onRetry: () => bloc.add(const ExerciseRetried()),
                ),
                ExerciseStatus.ready => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.lg,
                  children: [
                    if (state.showsBanner)
                      ExerciseSessionBanner(
                        title: state.bannerTitle,
                        time: state.bannerTime,
                        onOpen: () {
                          FeedbackScope.cue(context, cue: FeedbackCue.chime);
                          unawaited(
                            context.router.pushPath(AppPaths.exerciseLive),
                          );
                        },
                      )
                    else
                      ExerciseStartCard(
                        sport: state.sport,
                        noteText: state.noteText,
                        startLabel: state.startLabel,
                        starting: state.starting,
                        onSportPicked: (sport) =>
                            bloc.add(ExerciseSportPicked(sport)),
                        onStart: () => bloc.add(const ExerciseStartRequested()),
                      ),
                    ExerciseHistoryHead(
                      totalsText: state.totalsText,
                      showTotals: !state.isEmpty,
                      sort: state.sort,
                      onSortPicked: (sort) =>
                          bloc.add(ExerciseSortPicked(sort)),
                    ),
                    WorkoutList(
                      workouts: state.sorted,
                      unit: state.unit,
                      onEdit: (workout) => unawaited(
                        _edit(context, workout: workout, unit: state.unit),
                      ),
                      onDelete: (workout) =>
                          unawaited(_delete(context, workout: workout)),
                      onSelected: (workout) => unawaited(
                        context.router.pushPath(
                          AppPaths.exerciseWorkoutPath(workout.id),
                        ),
                      ),
                    ),
                  ],
                ),
              },
            ],
          );
        },
      ),
    );
  }
}
