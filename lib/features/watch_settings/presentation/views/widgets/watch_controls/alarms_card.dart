import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../core/services/watch_link/domain/entities/watch_alarm.dart';
import '../../../bloc/watch_controls_bloc.dart';
import 'weekday_chips.dart';

class AlarmsCard extends StatelessWidget {
  const AlarmsCard({required this.alarms, required this.enabled, super.key});

  final List<WatchAlarm> alarms;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<WatchControlsBloc>();
    final used = alarms.map((alarm) => alarm.id).toSet();
    final free = [
      for (var id = 0; id < WatchAlarm.maxCount; id++)
        if (!used.contains(id)) id,
    ];

    Future<void> pick({
      required TimeOfDay initial,
      required ValueChanged<TimeOfDay> onPicked,
    }) async {
      final time = await showTimePicker(context: context, initialTime: initial);
      if (time != null) {
        onPicked(time);
      }
    }

    return Card(
      key: const Key('watch_controls_alarms'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                LocaleKeys.features_watchControls_alarms.tr(),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            for (final alarm in alarms) ...[
              ListTile(
                key: Key('watch_alarm_${alarm.id}'),
                contentPadding: EdgeInsets.zero,
                title: Text(
                  TimeOfDay(
                    hour: alarm.hour,
                    minute: alarm.minute,
                  ).format(context),
                ),
                subtitle: alarm.days == 0
                    ? Text(LocaleKeys.features_watchControls_once.tr())
                    : null,
                enabled: enabled,
                onTap: () => pick(
                  initial: TimeOfDay(hour: alarm.hour, minute: alarm.minute),
                  onPicked: (time) => bloc.add(
                    WatchControlsAlarmSaved(
                      alarm.copyWith(hour: time.hour, minute: time.minute),
                    ),
                  ),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Switch(
                      value: alarm.enabled,
                      onChanged: enabled
                          ? (on) => bloc.add(
                              WatchControlsAlarmSaved(
                                alarm.copyWith(enabled: on),
                              ),
                            )
                          : null,
                    ),
                    IconButton(
                      tooltip: LocaleKeys.features_watchControls_delete.tr(),
                      icon: const Icon(Icons.delete_outline),
                      onPressed: enabled
                          ? () => bloc.add(WatchControlsAlarmDeleted(alarm.id))
                          : null,
                    ),
                  ],
                ),
              ),
              WeekdayChips(
                mask: alarm.days,
                onChanged: enabled
                    ? (days) => bloc.add(
                        WatchControlsAlarmSaved(alarm.copyWith(days: days)),
                      )
                    : null,
              ),
            ],
            TextButton.icon(
              key: const Key('watch_alarm_add'),
              icon: const Icon(Icons.add_alarm),
              label: Text(LocaleKeys.features_watchControls_addAlarm.tr()),
              onPressed: enabled && free.isNotEmpty
                  ? () => pick(
                      initial: TimeOfDay.now(),
                      onPicked: (time) => bloc.add(
                        WatchControlsAlarmSaved(
                          WatchAlarm(
                            id: free.first,
                            hour: time.hour,
                            minute: time.minute,
                          ),
                        ),
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
