import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart' show listEquals;
import 'package:injectable/injectable.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/error/guard.dart';
import '../../../../core/error/typedef.dart';
import '../../../../core/services/watch_link/domain/entities/watch_alarm.dart';
import '../../../../core/services/watch_link/domain/entities/watch_contact.dart';
import '../../../../core/services/watch_link/domain/enums/watch_option.dart';
import '../../../../core/services/watch_link/domain/watch_settings_protocol.dart';
import '../../../../core/storage/key_value_stores.dart';
import '../../../health/domain/repositories/health_repository.dart';
import '../../domain/entities/watch_sync_status.dart';
import '../../domain/repositories/watch_settings_repository.dart';
import '../services/watch_write_queue.dart';

@LazySingleton(as: IWatchSettingsRepository)
class WatchSettingsRepositoryImpl implements IWatchSettingsRepository {
  const WatchSettingsRepositoryImpl({
    required IWatchSettingsProtocol protocol,
    required IPreferencesStore store,
    required WatchWriteQueue writeQueue,
    required IHealthRepository health,
  }) : _protocol = protocol,
       _store = store,
       _queue = writeQueue,
       _health = health;
  final IWatchSettingsProtocol _protocol;
  final IPreferencesStore _store;
  final WatchWriteQueue _queue;
  final IHealthRepository _health;

  static const String profileKey = 'watch_settings.profile';
  static const String contactsKey = 'watch_settings.contacts';
  static const String snapshotKey = 'watch_settings.snapshot';
  static const List<int> _defaultProfile = [170, 65, 30, 0];

  @override
  Stream<WatchSyncStatus> get syncStatus => _queue.statuses;

  @override
  ResultFuture<void> retryFailedWrites() =>
      guard(() async => _queue.retryFailed());

  @override
  ResultFuture<List<int>> readOption({required WatchOption option}) =>
      guard(() async {
        if (option != WatchOption.profile) {
          return _corrected(
            key: WatchSettingKey.option(option),
            values: await _protocol.readOption(option: option),
          );
        }
        final stored = _store.getString(key: profileKey);
        return stored == null
            ? _defaultProfile
            : List<int>.from(jsonDecode(stored) as List);
      });

  @override
  ResultFuture<List<int>> setOption({
    required WatchOption option,
    required List<int> values,
  }) => guard(() async {
    final key = WatchSettingKey.option(option);
    if (option == WatchOption.profile) {
      await _store.setString(key: profileKey, value: jsonEncode(values));
    } else {
      await _remember(key: key, values: values);
    }
    void pullReadings() {
      // Like the vendor app, ask for today's series once periodic
      // measuring is on; readings land in the saved days.
      if (option == WatchOption.heartRateInterval && values.first > 0) {
        unawaited(_health.sync());
      }
    }

    _queue.enqueue(
      key: key,
      write: () async {
        await _protocol.writeOption(option: option, values: values);
        pullReadings();
      },
      confirm: option == WatchOption.profile
          ? null
          : () async {
              final matches = _holds(
                option: option,
                actual: await _protocol.readOption(option: option),
                wanted: values,
              );
              if (matches) {
                pullReadings();
              }
              return matches;
            },
    );
    return values;
  });

  @override
  ResultFuture<List<WatchAlarm>> readAlarms() => guard(_protocol.readAlarms);

  @override
  ResultFuture<void> saveAlarm({required WatchAlarm alarm}) => guard(() async {
    await _editAlarms(
      (alarms) => [...alarms.where((a) => a.id != alarm.id), alarm],
    );
    _queue.enqueue(
      key: WatchSettingKey.alarm(alarm.id),
      write: () => _protocol.saveAlarm(alarm: alarm),
      confirm: () async => (await _protocol.readAlarms()).contains(alarm),
    );
  });

  @override
  ResultFuture<void> deleteAlarm({required int id}) => guard(() async {
    await _editAlarms((alarms) => [...alarms.where((a) => a.id != id)]);
    _queue.enqueue(
      key: WatchSettingKey.alarm(id),
      write: () => _protocol.deleteAlarm(id: id),
      confirm: () async =>
          (await _protocol.readAlarms()).every((alarm) => alarm.id != id),
    );
  });

  @override
  ResultFuture<List<WatchContact>> readContacts() =>
      guard(() async => _contacts());

  @override
  ResultFuture<List<WatchContact>> saveContact({
    required WatchContact contact,
  }) => guard(() async {
    final contacts = await _storeContacts([
      ..._contacts().where((c) => c.id != contact.id),
      contact,
    ]);
    _queue.enqueue(
      key: WatchSettingKey.contact(contact.id),
      write: () => _protocol.saveContact(contact: contact),
    );
    return contacts;
  });

  @override
  ResultFuture<List<WatchContact>> deleteContact({required int id}) =>
      guard(() async {
        final contacts = await _storeContacts([
          ..._contacts().where((c) => c.id != id),
        ]);
        _queue.enqueue(
          key: WatchSettingKey.contact(id),
          write: () => _protocol.deleteContact(id: id),
        );
        return contacts;
      });

  @override
  ResultFuture<void> findWatch() => guard(_protocol.findWatch);

  List<WatchContact> _contacts() => [
    for (final entry
        in jsonDecode(_store.getString(key: contactsKey) ?? '[]') as List)
      if (entry case [final int id, final String name, final String number])
        WatchContact(id: id, name: name, number: number),
  ];

  Future<List<WatchContact>> _storeContacts(List<WatchContact> contacts) async {
    contacts.sort((a, b) => a.id.compareTo(b.id));
    await _store.setString(
      key: contactsKey,
      value: jsonEncode([
        for (final c in contacts) [c.id, c.name, c.number],
      ]),
    );
    return contacts;
  }

  @override
  ResultFuture<int> readTimeFormat() => guard(_protocol.readTimeFormat);
  @override
  ResultFuture<int> setTimeFormat({required int value}) => _setOne(
    key: WatchSettingKey.timeFormat,
    value: value,
    write: () => _protocol.setTimeFormat(value: value),
    read: _protocol.readTimeFormat,
  );
  @override
  ResultFuture<int> readUnits() => guard(_protocol.readUnits);
  @override
  ResultFuture<int> setUnits({required int value}) => _setOne(
    key: WatchSettingKey.units,
    value: value,
    write: () => _protocol.setUnits(value: value),
    read: _protocol.readUnits,
  );
  @override
  ResultFuture<({int current, Set<int> supported})> readLanguage() =>
      guard(_protocol.readLanguage);
  @override
  ResultFuture<void> setLanguage({required int value}) => guard(() async {
    await _remember(key: WatchSettingKey.language, values: [value]);
    _queue.enqueue(
      key: WatchSettingKey.language,
      write: () => _protocol.setLanguage(value: value),
      confirm: () async => (await _protocol.readLanguage()).current == value,
    );
  });

  @override
  ResultFuture<int> readDisplayTime() => guard(_protocol.readDisplayTime);

  @override
  ResultFuture<int> setDisplayTime({required int seconds}) => _setOne(
    key: WatchSettingKey.displayTime,
    value: seconds,
    write: () => _protocol.setDisplayTime(seconds: seconds),
    read: _protocol.readDisplayTime,
  );

  @override
  ResultFuture<int> readStepGoal() => guard(_protocol.readStepGoal);

  @override
  ResultFuture<int> setStepGoal({required int steps}) => _setOne(
    key: WatchSettingKey.stepGoal,
    value: steps,
    write: () => _protocol.setStepGoal(steps: steps),
    read: _protocol.readStepGoal,
  );

  /// The saved copy holds what the user wants, so a write still waiting or
  /// failed never leaves it behind the watch's old value.
  ResultFuture<int> _setOne({
    required String key,
    required int value,
    required Future<void> Function() write,
    required Future<int> Function() read,
  }) => guard(() async {
    await _remember(key: key, values: [value]);
    _queue.enqueue(
      key: key,
      write: write,
      confirm: () async => await read() == value,
    );
    return value;
  });

  @override
  ResultFuture<int> checkSavedSettings() => guard(() async {
    final before = _snapshot();
    final found = <String, List<int>>{};
    var differing = 0;
    for (final item in _items) {
      if (_queue.isQueued(key: item.key)) {
        continue;
      }
      final read = await _tryRead(item.read);
      if (read == null) {
        continue;
      }
      final now = _corrected(key: item.key, values: read);
      final saved = before.items[item.key];
      if (saved == null) {
        found[item.key] = now;
      } else if (!_same(key: item.key, a: saved, b: now)) {
        differing++;
      }
    }
    final alarms = await _tryRead(_protocol.readAlarms);
    final savedAlarms = before.alarms;
    if (alarms != null && savedAlarms != null) {
      differing += savedAlarms
          .where((a) => !_alarmQueued(a) && !alarms.contains(a))
          .length;
    }
    // Read again: the user may have changed a setting while the watch answered.
    final latest = _snapshot();
    for (final entry in found.entries) {
      latest.items.putIfAbsent(entry.key, () => entry.value);
    }
    latest.alarms ??= alarms;
    await _store.setString(key: snapshotKey, value: latest.encode());
    return differing;
  });

  @override
  ResultFuture<({int sent, int failed})> restoreSavedSettings() =>
      guard(() async {
        final saved = _snapshot();
        var sent = 0;
        var failed = 0;
        Future<void> send(Future<Object?> Function() write) async {
          try {
            await write();
            sent++;
          } on AppException {
            failed++;
          }
        }

        for (final item in _items) {
          final before = _queue.isQueued(key: item.key)
              ? null
              : saved.items[item.key];
          final now = await _tryRead(item.read);
          if (before != null &&
              (now == null || !_same(key: item.key, a: before, b: now))) {
            await send(() => item.write(before));
          }
        }
        final alarms = await _tryRead(_protocol.readAlarms) ?? const [];
        for (final alarm in [
          ...?saved.alarms,
        ].where((a) => !_alarmQueued(a) && !alarms.contains(a))) {
          await send(() => _protocol.saveAlarm(alarm: alarm));
        }
        for (final contact in _contacts()) {
          await send(() => _protocol.saveContact(contact: contact));
        }
        final profile = _store.getString(key: profileKey);
        if (profile != null) {
          await send(
            () => _protocol.writeOption(
              option: WatchOption.profile,
              values: List<int>.from(jsonDecode(profile) as List),
            ),
          );
        }
        return (sent: sent, failed: failed);
      });

  @override
  ResultFuture<void> keepWatchSettings() => guard(() async {
    final onWatch = <String, List<int>>{};
    for (final item in _items) {
      final now = _queue.isQueued(key: item.key)
          ? null
          : await _tryRead(item.read);
      if (now != null) {
        onWatch[item.key] = now;
      }
    }
    final alarms = await _tryRead(_protocol.readAlarms);
    // Read again: the user may have changed a setting while the watch answered.
    final latest = _snapshot();
    for (final entry in onWatch.entries) {
      if (!_queue.isQueued(key: entry.key)) {
        latest.items[entry.key] = entry.value;
      }
    }
    if (alarms != null) {
      latest.alarms = [
        ...alarms.where((a) => !_alarmQueued(a)),
        ...?latest.alarms?.where(_alarmQueued),
      ];
    }
    await _store.setString(key: snapshotKey, value: latest.encode());
  });

  /// What the phone holds a copy of. Alarms, contacts and the profile are
  /// handled apart; the profile and contacts live only on the phone.
  List<
    ({
      String key,
      Future<List<int>> Function() read,
      Future<Object?> Function(List<int>) write,
    })
  >
  get _items => [
    for (final option in WatchOption.values)
      if (option != WatchOption.profile)
        (
          key: WatchSettingKey.option(option),
          read: () => _protocol.readOption(option: option),
          write: (values) =>
              _protocol.writeOption(option: option, values: values),
        ),
    (
      key: WatchSettingKey.stepGoal,
      read: () async => [await _protocol.readStepGoal()],
      write: (values) => _protocol.setStepGoal(steps: values.first),
    ),
    (
      key: WatchSettingKey.units,
      read: () async => [await _protocol.readUnits()],
      write: (values) => _protocol.setUnits(value: values.first),
    ),
    (
      key: WatchSettingKey.timeFormat,
      read: () async => [await _protocol.readTimeFormat()],
      write: (values) => _protocol.setTimeFormat(value: values.first),
    ),
    (
      key: WatchSettingKey.language,
      read: () async => [(await _protocol.readLanguage()).current],
      write: (values) => _protocol.setLanguage(value: values.first),
    ),
    (
      key: WatchSettingKey.displayTime,
      read: () async => [await _protocol.readDisplayTime()],
      write: (values) => _protocol.setDisplayTime(seconds: values.first),
    ),
  ];

  bool _alarmQueued(WatchAlarm alarm) =>
      _queue.isQueued(key: WatchSettingKey.alarm(alarm.id));

  /// Null when the watch does not answer, which also covers a setting this
  /// watch does not have.
  Future<T?> _tryRead<T>(Future<T> Function() read) async {
    try {
      return await read();
    } on AppException {
      return null;
    }
  }

  bool _holds({
    required WatchOption option,
    required List<int> actual,
    required List<int> wanted,
  }) => _same(
    key: WatchSettingKey.option(option),
    a: actual.take(wanted.length).toList(),
    b: wanted,
  );

  // The watch counts the cups drunk itself, so only the first four count.
  bool _same({
    required String key,
    required List<int> a,
    required List<int> b,
  }) => key == WatchSettingKey.option(WatchOption.drinkWater)
      ? listEquals(a.take(4).toList(), b.take(4).toList())
      : listEquals(a, b);

  /// The watch zeroes a heart rate interval the vendor app does not offer, so
  /// one found on the watch is switched off the same way.
  List<int> _corrected({required String key, required List<int> values}) {
    final interval = WatchSettingKey.option(WatchOption.heartRateInterval);
    if (key != interval ||
        values.isEmpty ||
        WatchOption.heartRateIntervals.contains(values.first)) {
      return values;
    }
    _queue.enqueue(
      key: key,
      write: () => _protocol.writeOption(
        option: WatchOption.heartRateInterval,
        values: const [0],
      ),
      confirm: () async => _holds(
        option: WatchOption.heartRateInterval,
        actual: await _protocol.readOption(
          option: WatchOption.heartRateInterval,
        ),
        wanted: const [0],
      ),
      automatic: true,
    );
    return const [0];
  }

  _Snapshot _snapshot() {
    try {
      final snapshot = _Snapshot.decode(_store.getString(key: snapshotKey));
      // Copies saved before the interval list was fixed may hold 12.
      final key = WatchSettingKey.option(WatchOption.heartRateInterval);
      final saved = snapshot.items[key];
      if (saved != null) {
        snapshot.items[key] = [
          WatchOption.nearestHeartRateInterval(code: saved.firstOrNull ?? 0),
        ];
      }
      return snapshot;
    } on FormatException {
      return _Snapshot(items: {}, alarms: null);
    }
  }

  Future<void> _remember({
    required String key,
    required List<int> values,
  }) async {
    final saved = _snapshot();
    saved.items[key] = values;
    await _store.setString(key: snapshotKey, value: saved.encode());
  }

  /// Leaves the alarms unsaved when the phone has not taken a copy yet, so the
  /// first copy still comes from the watch.
  Future<void> _editAlarms(
    List<WatchAlarm> Function(List<WatchAlarm> alarms) edit,
  ) async {
    final saved = _snapshot();
    final alarms = saved.alarms;
    if (alarms == null) {
      return;
    }
    saved.alarms = edit(alarms);
    await _store.setString(key: snapshotKey, value: saved.encode());
  }
}

/// Null alarms mean none have been saved yet, which differs from no alarms.
class _Snapshot {
  _Snapshot({required this.items, required this.alarms});

  factory _Snapshot.decode(String? stored) {
    if (stored == null) {
      return _Snapshot(items: {}, alarms: null);
    }
    final json = jsonDecode(stored) as Map<String, Object?>;
    final alarms = json['alarms'] as List?;
    return _Snapshot(
      items: {
        for (final entry in (json['items']! as Map<String, Object?>).entries)
          entry.key: List<int>.from(entry.value! as List),
      },
      alarms: alarms == null
          ? null
          : [
              for (final a in alarms)
                if (a case [
                  final int id,
                  final int hour,
                  final int minute,
                  final int enabled,
                  final int days,
                ])
                  WatchAlarm(
                    id: id,
                    hour: hour,
                    minute: minute,
                    enabled: enabled == 1,
                    days: days,
                  ),
            ],
    );
  }

  final Map<String, List<int>> items;
  List<WatchAlarm>? alarms;

  String encode() => jsonEncode({
    'items': items,
    'alarms': alarms == null
        ? null
        : [
            for (final a in alarms!)
              [a.id, a.hour, a.minute, if (a.enabled) 1 else 0, a.days],
          ],
  });
}
