import 'dart:convert';

import 'package:ultima_companion/core/services/watch_link/data/moyoung/moyoung_session.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/watch_alarm.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/watch_contact.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/watch_option.dart';
import 'package:ultima_companion/core/services/watch_link/domain/watch_settings_protocol.dart';
import 'package:ultima_companion/core/storage/key_value_stores.dart';

import 'probe_setting.dart';

class ProbeSettings {
  const ProbeSettings({
    required IWatchSettingsProtocol protocol,
    required IPreferencesStore preferences,
    required MoYoungSession session,
  }) : _protocol = protocol,
       _session = session,
       _preferences = preferences;

  static const String _profileKey = 'watch_settings.profile';
  static const String _contactsKey = 'watch_settings.contacts';
  static const List<int> _defaultProfile = [170, 65, 30, 0];

  final IWatchSettingsProtocol _protocol;
  final IPreferencesStore _preferences;
  final MoYoungSession _session;

  List<ProbeSetting> get all => [
    _single(
      name: 'timeFormat',
      read: _protocol.readTimeFormat,
      write: ({required int value}) => _protocol.setTimeFormat(value: value),
      change: ({required int value}) => 1 - value,
    ),
    _single(
      name: 'units',
      read: _protocol.readUnits,
      write: ({required int value}) => _protocol.setUnits(value: value),
      change: ({required int value}) => 1 - value,
    ),
    _single(
      name: 'language',
      read: () async => (await _protocol.readLanguage()).current,
      write: ({required int value}) async {
        if ((await _protocol.readLanguage()).current != value) {
          return _protocol.setLanguage(value: value);
        }
        await _session.send(command: 0x1b, payload: [value]);
        return null;
      },
      change: ({required int value}) => value == 0 ? 5 : 0,
    ),
    _single(
      name: 'displayTime',
      read: _protocol.readDisplayTime,
      write: ({required int value}) => _protocol.setDisplayTime(seconds: value),
      change: ({required int value}) => value == 10 ? 15 : 10,
    ),
    _single(
      name: 'stepGoal',
      read: _protocol.readStepGoal,
      write: ({required int value}) => _protocol.setStepGoal(steps: value),
      change: ({required int value}) => value == 10000 ? 11000 : 10000,
    ),
    _option(option: WatchOption.raiseToWake, change: _flipFirst),
    _option(
      option: WatchOption.raiseToWakeHours,
      change: (v) => [v[0], v[1] == 1320 ? 1260 : 1320],
    ),
    _option(
      option: WatchOption.doNotDisturb,
      change: (v) => v[0] == v[1] ? [1320, 420] : [0, 0],
    ),
    _option(option: WatchOption.sedentary, change: _flipFirst),
    _option(
      option: WatchOption.sedentaryDetails,
      change: (v) => [v[0] == 60 ? 45 : 60, ...v.skip(1)],
    ),
    _option(
      option: WatchOption.drinkWater,
      change: (v) => [v[0], v[1], v[2] == 8 ? 7 : 8, v[3], v[4]],
    ),
    _option(
      option: WatchOption.maxHeartRate,
      change: (v) => [v[0], v[1] == 140 ? 150 : 140],
    ),
    _option(
      option: WatchOption.heartRateInterval,
      change: (v) => [if (v[0] == 0) 1 else 0],
    ),
    _option(option: WatchOption.stressMonitoring, change: _flipFirst),
    _option(option: WatchOption.dailyGoals, change: _changeSteps),
    _option(option: WatchOption.trainingDayGoals, change: _changeSteps),
    _option(
      option: WatchOption.trainingDays,
      change: (v) => [1, v[1] == 42 ? 20 : 42],
    ),
    _option(option: WatchOption.temperatureUnit, change: _flipFirst),
    _option(option: WatchOption.powerSaving, change: _flipFirst),
    _option(
      option: WatchOption.cycleReminders,
      change: (v) => [if (v[0] == 0) 15 else 0, ...v.skip(1)],
    ),
    ProbeSetting(
      name: 'profile',
      read: () async {
        final stored = _preferences.getString(key: _profileKey);
        return stored == null
            ? _defaultProfile
            : List<Object>.from(jsonDecode(stored) as List);
      },
      write: ({required values}) => _protocol.writeOption(
        option: WatchOption.profile,
        values: values.cast<int>(),
      ),
      change: ({required original}) => [
        original[0],
        (original[1] as int) + 1,
        original[2],
        original[3],
      ],
    ),
    ProbeSetting(
      name: 'alarm',
      read: () async {
        final alarm = (await _protocol.readAlarms()).firstOrNull;
        return alarm == null
            ? null
            : [
                alarm.id,
                alarm.hour,
                alarm.minute,
                if (alarm.enabled) 1 else 0,
                alarm.days,
              ];
      },
      write: ({required values}) {
        final v = values.cast<int>();
        return _protocol.saveAlarm(
          alarm: WatchAlarm(
            id: v[0],
            hour: v[1],
            minute: v[2],
            enabled: v[3] == 1,
            days: v[4],
          ),
        );
      },
      change: ({required original}) => [
        ...original.take(3),
        1 - (original[3] as int),
        original[4],
      ],
    ),
    ProbeSetting(
      name: 'contact',
      read: () async {
        final stored = jsonDecode(
          _preferences.getString(key: _contactsKey) ?? '[]',
        );
        final first = (stored as List<Object?>).firstOrNull;
        return first == null ? null : List<Object>.from(first as List);
      },
      write: ({required values}) => _protocol.saveContact(
        contact: WatchContact(
          id: values[0] as int,
          name: values[1] as String,
          number: values[2] as String,
        ),
      ),
      change: ({required original}) => [
        original[0],
        '${original[1]} x',
        original[2],
      ],
    ),
  ];

  static List<int> _flipFirst(List<int> v) => [if (v[0] == 0) 1 else 0];

  static List<int> _changeSteps(List<int> v) => [
    if (v[0] == 10000) 9000 else 10000,
    ...v.skip(1),
  ];

  ProbeSetting _single({
    required String name,
    required Future<int> Function() read,
    required Future<Object?> Function({required int value}) write,
    required int Function({required int value}) change,
  }) => ProbeSetting(
    name: name,
    read: () async => [await read()],
    write: ({required values}) => write(value: values.first as int),
    change: ({required original}) => [change(value: original.first as int)],
  );

  ProbeSetting _option({
    required WatchOption option,
    required List<int> Function(List<int> values) change,
  }) => ProbeSetting(
    name: option.name,
    read: () => _protocol.readOption(option: option),
    write: ({required values}) =>
        _protocol.writeOption(option: option, values: values.cast<int>()),
    change: ({required original}) => change(original.cast<int>()),
  );
}
