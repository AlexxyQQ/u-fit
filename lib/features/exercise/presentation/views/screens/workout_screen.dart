import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../config/constants/paths/app_path.dart';
import '../../../../../core/presentation/presentation_exports.dart';
import '../../bloc/workout_cubit.dart';
import '../../enums/exercise_status.dart';
import '../../enums/workout_notice.dart';
import '../widgets/workout/widgets_exports.dart';

@RoutePage()
class WorkoutScreen extends StatelessWidget implements AutoRouteWrapper {
  const WorkoutScreen({
    @PathParam(AppPaths.exerciseWorkoutParam) required this.id,
    super.key,
  });

  static const double gap = 16;

  final String id;

  @override
  Widget wrappedRoute(BuildContext context) => BlocProvider<WorkoutCubit>(
    create: (_) {
      final cubit = context.read<GetIt>()<WorkoutCubit>(param1: id);
      unawaited(cubit.load());
      return cubit;
    },
    child: this,
  );

  Future<void> _edit(BuildContext context, WorkoutState state) async {
    final workout = state.workout;
    if (workout == null) {
      return;
    }
    final cubit = context.read<WorkoutCubit>();
    final edited = await WorkoutDialogs.edit(
      context: context,
      workout: workout,
      unit: state.unit,
    );
    if (edited != null) {
      await cubit.edit(workout: edited);
    }
  }

  Future<void> _delete(BuildContext context, WorkoutState state) async {
    final workout = state.workout;
    if (workout == null) {
      return;
    }
    final cubit = context.read<WorkoutCubit>();
    if (await WorkoutDialogs.confirmDelete(
      context: context,
      workout: workout,
    )) {
      await cubit.delete();
    }
  }

  @override
  Widget build(BuildContext context) {
    Localizations.localeOf(context);
    return Scaffold(
      body: AppContent(
        child: BlocConsumer<WorkoutCubit, WorkoutState>(
          listenWhen: (previous, current) =>
              current.notice != null &&
              current.notice != WorkoutNotice.notFound &&
              previous.notice != current.notice,
          listener: (context, state) {
            final notice = state.notice;
            if (notice == null) {
              return;
            }
            ModalService.showToast(
              context: context,
              message: notice.message,
              tone: notice.tone,
            );
            if (notice == WorkoutNotice.deleted) {
              unawaited(context.router.maybePop());
            }
          },
          builder: (context, state) {
            final workout = state.workout;
            final cubit = context.read<WorkoutCubit>();
            return ListView(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.xl,
                MediaQuery.paddingOf(context).top + AppSpacing.lg,
                AppSpacing.xl,
                AppSpacing.xl,
              ),
              children: [
                BackLink(
                  identifier: 'workout_back',
                  label: LocaleKeys.features_exercise_summary_back.tr(),
                ),
                const SizedBox(height: AppSpacing.lg),
                if (state.status == ExerciseStatus.failure)
                  StateView(
                    identifier: 'workout_error',
                    tone: StatusTone.error,
                    title: LocaleKeys.features_exercise_history_loadFailed.tr(),
                    message: WorkoutNotice.notFound.message,
                    actionLabel: LocaleKeys.features_exercise_history_retry
                        .tr(),
                    onAction: () => unawaited(cubit.load()),
                  )
                else if (workout == null)
                  Center(
                    child: CircularProgressIndicator(
                      semanticsLabel: LocaleKeys.features_exercise_history_title
                          .tr(),
                    ),
                  )
                else
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: gap,
                    children: [
                      WorkoutHead(workout: workout, title: state.sportName),
                      WorkoutHero(state: state),
                      WorkoutStatGrid(items: state.stats, valueSize: 18),
                      if (workout.hasHeart) WorkoutHeartCard(state: state),
                      if (state.splits.isNotEmpty) WorkoutSplits(state: state),
                      WorkoutSaveActions(
                        state: state,
                        onSave: () => unawaited(cubit.save()),
                        onStrava: () => unawaited(cubit.shareToStrava()),
                      ),
                      if (state.saved)
                        WorkoutManageActions(
                          enabled: !state.saving,
                          onEdit: () => unawaited(_edit(context, state)),
                          onDelete: () => unawaited(_delete(context, state)),
                        ),
                    ],
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
