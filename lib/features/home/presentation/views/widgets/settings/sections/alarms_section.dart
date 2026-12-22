import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../../core/presentation/presentation_exports.dart';
import '../../../../../../../core/services/watch_link/domain/entities/watch_alarm.dart';
import '../../../../../../watch_connection/presentation/bloc/watch_connection_bloc.dart';
import '../../../../../../watch_settings/presentation/bloc/watch_controls_bloc.dart';
import '../widgets_exports.dart';
import 'alarm_day_chips.dart';
import 'alarm_editor_sheet.dart';

class AlarmsSettingsSection extends StatelessWidget {
  const AlarmsSettingsSection({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<WatchControlsBloc>(
    create: (_) =>
        context.read<GetIt>()<WatchControlsBloc>()
          ..add(const WatchControlsStarted()),
    child: const _AlarmsGroup(),
  );
}

class _AlarmsGroup extends StatelessWidget {
  const _AlarmsGroup();

  @override
  Widget build(BuildContext context) {
    final connected = context.watch<WatchConnectionBloc>().state.isReady;
    return BlocBuilder<WatchControlsBloc, WatchControlsState>(
      builder: (context, state) {
        final enabled = connected && state.ready;
        final alarms = state.alarms ?? const <WatchAlarm>[];
        final used = alarms.map((alarm) => alarm.id).toSet();
        final free = [
          for (var id = 0; id < WatchAlarm.maxCount; id++)
            if (!used.contains(id)) id,
        ];

        void edit(WatchAlarm alarm, {required bool isNew}) {
          final bloc = context.read<WatchControlsBloc>();
          unawaited(
            ModalService.showSheet<void>(
              context: context,
              builder: (_) => AlarmEditorSheet(
                alarm: alarm,
                onSave: (saved) => bloc.add(WatchControlsAlarmSaved(saved)),
                onDelete: isNew
                    ? null
                    : () => bloc.add(WatchControlsAlarmDeleted(alarm.id)),
              ),
            ),
          );
        }

        return SettingsGroup(
          identifier: 'settings_group_alarms',
          title: LocaleKeys.features_home_settings_alarms_title.tr(),
          summary: LocaleKeys.features_home_settings_alarms_summary.tr(),
          children: [
            SettingsCard(
              children: [
                if (alarms.isEmpty)
                  SettingsFootNote(
                    LocaleKeys.features_home_alarmsSection_empty.tr(),
                  ),
                for (final alarm in alarms)
                  _AlarmRow(
                    alarm: alarm,
                    enabled: enabled,
                    onTap: () => edit(alarm, isNew: false),
                    onToggle: (on) => context.read<WatchControlsBloc>().add(
                      WatchControlsAlarmSaved(alarm.copyWith(enabled: on)),
                    ),
                  ),
                SettingsPillButton(
                  identifier: 'settings_alarm_add',
                  wide: true,
                  label: free.isEmpty
                      ? LocaleKeys.features_home_alarmsSection_full.tr(
                          namedArgs: {'count': '${WatchAlarm.maxCount}'},
                        )
                      : LocaleKeys.features_home_alarmsSection_add.tr(),
                  onPressed: enabled && free.isNotEmpty
                      ? () => edit(
                          WatchAlarm(id: free.first, hour: 7, minute: 0),
                          isNew: true,
                        )
                      : null,
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _AlarmRow extends StatelessWidget {
  const _AlarmRow({
    required this.alarm,
    required this.enabled,
    required this.onTap,
    required this.onToggle,
  });

  final WatchAlarm alarm;
  final bool enabled;
  final VoidCallback onTap;
  final ValueChanged<bool> onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final time = MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay(hour: alarm.hour, minute: alarm.minute),
      alwaysUse24HourFormat: true,
    );
    return Row(
      spacing: 8,
      children: [
        Expanded(
          child: Semantics(
            identifier: 'settings_alarm_${alarm.id}',
            label: LocaleKeys.features_home_alarmsSection_edit.tr(
              namedArgs: {'time': time},
            ),
            button: true,
            excludeSemantics: true,
            child: InkWell(
              key: Key('settings_alarm_${alarm.id}'),
              onTap: enabled ? onTap : null,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 52),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        time,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      Text(
                        alarmRepeatText(alarm.days),
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 11.5,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        Semantics(
          identifier: 'settings_alarm_switch_${alarm.id}',
          label: LocaleKeys.features_home_alarmsSection_toggle.tr(
            namedArgs: {'time': time},
          ),
          toggled: alarm.enabled,
          child: Opacity(
            opacity: enabled ? 1 : 0.45,
            child: InkWell(
              key: Key('settings_alarm_switch_${alarm.id}'),
              onTap: enabled ? () => onToggle(!alarm.enabled) : null,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 44, minHeight: 52),
                child: Center(child: SettingsPillSwitch(on: alarm.enabled)),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
