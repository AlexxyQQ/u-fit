import 'dart:convert';

import '../../../../error/app_exception.dart';
import '../../domain/entities/watch_alarm.dart';
import '../../domain/entities/watch_contact.dart';
import '../../domain/enums/watch_option.dart';
import 'moyoung_commands.dart';
import 'moyoung_text.dart';

typedef MoYoungQuery = ({int command, List<int> payload, List<int> prefix});
typedef MoYoungWrite = ({int command, List<int> payload});

/// Byte layouts for the settings, alarms and contacts.
abstract final class MoYoungOptions {
  static const MoYoungQuery alarmsQuery = (
    command: 0xb9,
    payload: [0x15, 0x04],
    prefix: [0x15, 0x04],
  );
  static const int _contactField = 20;

  static MoYoungQuery _plain(int command, [List<int> sub = const []]) =>
      (command: command, payload: sub, prefix: sub);

  /// Null when the watch has no way to report the option.
  static MoYoungQuery? query({required WatchOption option}) => switch (option) {
    WatchOption.raiseToWake => _plain(0x28),
    WatchOption.raiseToWakeHours => _plain(0x82),
    WatchOption.doNotDisturb => _plain(0x81),
    WatchOption.sedentary => _plain(0x2d),
    WatchOption.sedentaryDetails => _plain(0x83),
    WatchOption.drinkWater => _plain(0x87, const [0x01]),
    WatchOption.maxHeartRate => _plain(0x87, const [0x02]),
    WatchOption.heartRateInterval => _plain(0x2f),
    WatchOption.stressMonitoring => (
      command: 0xb9,
      payload: const [0x11, 0x01, 0x00],
      prefix: const [0x11, 0x01],
    ),
    WatchOption.dailyGoals => _plain(0xb9, const [0x10, 0x00]),
    WatchOption.trainingDayGoals => _plain(0xb9, const [0x10, 0x01]),
    WatchOption.trainingDays => _plain(0xb9, const [0x10, 0x02]),
    WatchOption.temperatureUnit => _plain(0x8c),
    WatchOption.powerSaving => _plain(0xa4),
    WatchOption.cycleReminders => _plain(0x85),
    WatchOption.profile => null,
  };

  /// [data] is the reply payload without the query prefix.
  static List<int> decode({
    required WatchOption option,
    required List<int> data,
  }) {
    List<int> first(int count) {
      _require(data.length >= count);
      return data.sublist(0, count);
    }

    switch (option) {
      case WatchOption.raiseToWakeHours:
      case WatchOption.doNotDisturb:
        first(4);
        return [
          MoYoungCommands.readU16le(bytes: data, offset: 0),
          MoYoungCommands.readU16le(bytes: data, offset: 2),
        ];
      case WatchOption.drinkWater:
        final [on, hour, minute, cups, interval, drunk] = first(6);
        return [on, hour * 60 + minute, cups, interval, drunk];
      case WatchOption.dailyGoals:
      case WatchOption.trainingDayGoals:
        final goals = <int, int>{
          for (var i = 0; i + 5 <= data.length; i += 5)
            data[i]: MoYoungCommands.readU32le(bytes: data, offset: i + 1),
        };
        _require(const [1, 2, 4].every(goals.containsKey));
        return [goals[1]!, goals[2]!, goals[4]!];
      case WatchOption.cycleReminders:
        first(8);
        return [
          data[0] & 0x0f,
          data[2],
          data[3],
          data[4],
          data[5],
          data[6] * 60 + data[7],
        ];
      case WatchOption.sedentaryDetails:
      case WatchOption.profile:
        return first(4);
      case WatchOption.maxHeartRate:
      case WatchOption.trainingDays:
        return first(2);
      case WatchOption.raiseToWake:
      case WatchOption.sedentary:
      case WatchOption.heartRateInterval:
      case WatchOption.stressMonitoring:
      case WatchOption.temperatureUnit:
      case WatchOption.powerSaving:
        return first(1);
    }
  }

  static MoYoungWrite write({
    required WatchOption option,
    required List<int> values,
  }) {
    final length = switch (option) {
      WatchOption.cycleReminders => 6,
      WatchOption.drinkWater => 5,
      WatchOption.sedentaryDetails || WatchOption.profile => 4,
      WatchOption.dailyGoals || WatchOption.trainingDayGoals => 3,
      WatchOption.raiseToWakeHours ||
      WatchOption.doNotDisturb ||
      WatchOption.maxHeartRate ||
      WatchOption.trainingDays => 2,
      _ => 1,
    };
    _validate(values.length == length && values.every((v) => v >= 0));
    // The watch zeroes any other code, so it is never sent.
    _validate(
      option != WatchOption.heartRateInterval ||
          WatchOption.heartRateIntervals.contains(values[0]),
    );
    List<int> time(int minutes) {
      _validate(minutes < 24 * 60);
      return [minutes ~/ 60, minutes % 60];
    }

    List<int> bytes(List<int> list) {
      _validate(list.every((v) => v <= 0xff));
      return list;
    }

    List<int> goals(int kind) => [
      0x00,
      kind,
      0x01,
      ...MoYoungCommands.u32le(value: values[0]),
      0x02,
      ...MoYoungCommands.u32le(value: values[1]),
      0x04,
      ...MoYoungCommands.u32le(value: values[2]),
      ...const [0, 0, 0, 0, 0],
    ];

    return switch (option) {
      WatchOption.raiseToWake => (command: 0x18, payload: bytes(values)),
      WatchOption.raiseToWakeHours => (
        command: 0x72,
        payload: [...time(values[0]), ...time(values[1])],
      ),
      WatchOption.doNotDisturb => (
        command: 0x71,
        payload: [...time(values[0]), ...time(values[1])],
      ),
      WatchOption.sedentary => (command: 0x1d, payload: bytes(values)),
      WatchOption.sedentaryDetails => (command: 0x73, payload: bytes(values)),
      WatchOption.drinkWater => (
        command: 0x77,
        payload: bytes([
          0x01,
          values[0],
          ...time(values[1]),
          values[2],
          values[3],
          values[4],
        ]),
      ),
      WatchOption.maxHeartRate => (
        command: 0x77,
        payload: bytes([0x02, ...values]),
      ),
      WatchOption.heartRateInterval => (command: 0x1f, payload: bytes(values)),
      WatchOption.stressMonitoring => (
        command: 0xb9,
        payload: bytes([0x01, 0x01, ...values]),
      ),
      WatchOption.dailyGoals => (command: 0xb9, payload: goals(0)),
      WatchOption.trainingDayGoals => (command: 0xb9, payload: goals(1)),
      WatchOption.trainingDays => (
        command: 0xb9,
        payload: bytes([0x00, 0x02, ...values]),
      ),
      WatchOption.temperatureUnit => (command: 0x7c, payload: bytes(values)),
      WatchOption.powerSaving => (command: 0x94, payload: bytes(values)),
      WatchOption.cycleReminders => (
        command: 0x75,
        payload: bytes([
          0xf0 | values[0],
          0x0f,
          ...values.sublist(1, 5),
          for (var i = 0; i < 4; i++) ...time(values[5]),
        ]),
      ),
      WatchOption.profile => (command: 0x12, payload: bytes(values)),
    };
  }

  /// [payload] starts with the query prefix and the alarm count.
  static List<WatchAlarm> alarms({required List<int> payload}) {
    _require(payload.length >= 3 && (payload.length - 3) % 8 == 0);
    return [
      for (var i = 3; i < payload.length; i += 8)
        WatchAlarm(
          id: payload[i],
          enabled: payload[i + 1] == 1,
          hour: payload[i + 3],
          minute: payload[i + 4],
          days: switch (payload[i + 2]) {
            0 => 0,
            1 => WatchAlarm.everyDay,
            _ => payload[i + 7],
          },
        ),
    ];
  }

  static MoYoungWrite saveAlarm({
    required WatchAlarm alarm,
    required DateTime now,
  }) {
    _validate(
      alarm.id >= 0 &&
          alarm.id < WatchAlarm.maxCount &&
          alarm.hour >= 0 &&
          alarm.hour < 24 &&
          alarm.minute >= 0 &&
          alarm.minute < 60 &&
          alarm.days >= 0 &&
          alarm.days <= WatchAlarm.everyDay,
    );
    // A one-time alarm carries the date of its next occurrence.
    var date = 0;
    if (alarm.days == 0) {
      var at = DateTime(now.year, now.month, now.day, alarm.hour, alarm.minute);
      if (!at.isAfter(now)) {
        at = DateTime(now.year, now.month, now.day + 1);
      }
      date = ((at.year - 2015) << 12) | (at.month << 8) | at.day;
    }
    return (
      command: 0xb9,
      payload: [
        0x05,
        0x00,
        alarm.id,
        if (alarm.enabled) 1 else 0,
        switch (alarm.days) {
          0 => 0,
          WatchAlarm.everyDay => 1,
          _ => 2,
        },
        alarm.hour,
        alarm.minute,
        (date >> 8) & 0xff,
        date & 0xff,
        alarm.days,
      ],
    );
  }

  static MoYoungWrite deleteAlarm({required int id}) {
    _validate(id >= 0 && id < WatchAlarm.maxCount);
    return (command: 0xb9, payload: [0x05, 0x02, id]);
  }

  static MoYoungWrite saveContact({required WatchContact contact}) {
    _validate(contact.id >= 0 && contact.id < WatchContact.maxCount);
    // Each text sits in a zero-padded field and keeps a terminating zero.
    List<int> field(String text) {
      final bytes = utf8Bytes(text: text, maxBytes: _contactField - 1);
      return [...bytes, ...List.filled(_contactField - bytes.length, 0)];
    }

    return (
      command: 0xf2,
      payload: [
        0x02,
        contact.id,
        0x01,
        // No avatar: width, height and address stay zero.
        ...const [0, 0, 0, 0, 0, 0],
        ...field(contact.name),
        ...field(contact.number),
      ],
    );
  }

  static List<int> utf8Bytes({required String text, required int maxBytes}) =>
      const Utf8Encoder().convert(
        MoYoungText.cutUtf8(
          text: MoYoungText.sanitize(text: text),
          maxBytes: maxBytes,
        ),
      );

  static MoYoungWrite deleteContact({required int id}) {
    _validate(id >= 0 && id < WatchContact.maxCount);
    return (command: 0xf2, payload: [0x01, id]);
  }

  static void _require(bool ok) {
    if (!ok) {
      throw const ParseException(debugMessage: 'Unexpected watch reply');
    }
  }

  static void _validate(bool ok) {
    if (!ok) {
      throw const ValidationException(debugMessage: 'Value out of range');
    }
  }
}
