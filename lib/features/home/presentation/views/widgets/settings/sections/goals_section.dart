import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../../core/services/watch_link/domain/enums/watch_option.dart';
import '../../../../../../watch_connection/presentation/bloc/watch_connection_bloc.dart';
import '../../../../../../watch_settings/presentation/bloc/watch_controls_bloc.dart';
import '../widgets_exports.dart';
import 'alarm_day_chips.dart';
import 'goal_scrub.dart';

class GoalsSettingsSection extends StatelessWidget {
  const GoalsSettingsSection({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<WatchControlsBloc>(
    create: (_) =>
        context.read<GetIt>()<WatchControlsBloc>()
          ..add(const WatchControlsStarted()),
    child: const _GoalsGroup(),
  );
}

class _GoalsGroup extends StatelessWidget {
  const _GoalsGroup();

  @override
  Widget build(BuildContext context) {
    final connected = context.watch<WatchConnectionBloc>().state.isReady;
    return BlocBuilder<WatchControlsBloc, WatchControlsState>(
      builder: (context, state) {
        final enabled = connected && state.ready;
        final bloc = context.read<WatchControlsBloc>();
        final goals = state.options[WatchOption.dailyGoals];
        final days = state.options[WatchOption.trainingDays];

        // Unread values stay locked so a guess is never written to the watch.
        Widget scrub({
          required int index,
          required String key,
          required String label,
          required String inputLabel,
          required String unit,
          required int min,
          required int max,
          required int step,
          bool divider = true,
        }) => GoalScrub(
          identifier: 'settings_goal_$key',
          divider: divider,
          label: label,
          inputLabel: inputLabel,
          unit: unit,
          min: min,
          max: max,
          step: step,
          value: goals != null && goals.length > index ? goals[index] : min,
          onChanged: enabled && goals != null && goals.length > index
              ? (v) => bloc.add(
                  WatchControlsOptionChanged(
                    option: WatchOption.dailyGoals,
                    values: [...goals]..[index] = v,
                  ),
                )
              : null,
        );

        final mask = days != null && days.length > 1 ? days[1] : 0;
        return SettingsGroup(
          identifier: 'settings_group_goals',
          title: LocaleKeys.features_home_settings_goals_title.tr(),
          summary: LocaleKeys.features_home_settings_goals_summary.tr(),
          children: [
            SettingsCard(
              divided: false,
              gap: 10,
              children: [
                scrub(
                  index: 0,
                  key: 'steps',
                  label: LocaleKeys.features_home_goalsSection_steps.tr(),
                  inputLabel: LocaleKeys.features_home_goalsSection_stepsInput
                      .tr(),
                  unit: '',
                  min: 2000,
                  max: 20000,
                  step: 100,
                ),
                scrub(
                  index: 1,
                  key: 'calories',
                  label: LocaleKeys.features_home_goalsSection_calories.tr(),
                  inputLabel: LocaleKeys
                      .features_home_goalsSection_caloriesInput
                      .tr(),
                  unit: LocaleKeys.features_home_goalsSection_kcal.tr(),
                  min: 100,
                  max: 1500,
                  step: 10,
                ),
                scrub(
                  index: 2,
                  key: 'minutes',
                  label: LocaleKeys.features_home_goalsSection_minutes.tr(),
                  inputLabel: LocaleKeys.features_home_goalsSection_minutesInput
                      .tr(),
                  unit: LocaleKeys.features_home_goalsSection_min.tr(),
                  divider: false,
                  min: 10,
                  max: 180,
                  step: 5,
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 8,
                  children: [
                    Text(
                      LocaleKeys.features_home_settings_goals_trainingDetail
                          .tr(),
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        fontSize: 11.5,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    SettingsDayChips(
                      identifier: 'settings_goal_training',
                      mask: mask,
                      onChanged: enabled && days != null
                          ? (next) => bloc.add(
                              WatchControlsOptionChanged(
                                option: WatchOption.trainingDays,
                                values: [next == 0 ? 0 : 1, next],
                              ),
                            )
                          : null,
                    ),
                  ],
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
