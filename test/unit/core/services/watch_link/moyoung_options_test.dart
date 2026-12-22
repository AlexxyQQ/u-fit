import 'package:flutter_test/flutter_test.dart';
import 'package:ultima_companion/core/error/app_exception.dart';
import 'package:ultima_companion/core/services/watch_link/data/moyoung/moyoung_options.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/watch_alarm.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/watch_contact.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/watch_option.dart';

List<int> _decode(WatchOption option, List<int> data) =>
    MoYoungOptions.decode(option: option, data: data);

void main() {
  test('decodes replies captured from the watch', () {
    expect(_decode(WatchOption.raiseToWakeHours, [0xa4, 0x01, 0x28, 0x05]), [
      420,
      1320,
    ]);
    expect(_decode(WatchOption.sedentaryDetails, [0x3c, 0x32, 0x29, 0x16]), [
      60,
      50,
      41,
      22,
    ]);
    expect(_decode(WatchOption.drinkWater, [0, 8, 0, 8, 0x5a, 0]), [
      0,
      480,
      8,
      90,
      0,
    ]);
    expect(_decode(WatchOption.maxHeartRate, [0, 0xb4]), [0, 180]);
    expect(
      _decode(WatchOption.cycleReminders, [
        0, 0x0f, 0x1c, 5, 6, 0x0e, 0, 0, 0, 0, 0, 0, 0, 0, 1, //
      ]),
      [0, 28, 5, 6, 14, 0],
    );
    expect(
      _decode(WatchOption.dailyGoals, [
        1, 0x10, 0x27, 0, 0, //
        2, 0x2c, 0x01, 0, 0, //
        3, 0x08, 0x20, 0, 0, //
        4, 0x1e, 0, 0, 0,
      ]),
      [10000, 300, 30],
    );
    expect(
      () => _decode(WatchOption.drinkWater, [0, 8]),
      throwsA(isA<ParseException>()),
    );
  });

  test('encodes writes and rejects values out of range', () {
    final water = MoYoungOptions.write(
      option: WatchOption.drinkWater,
      values: [1, 480, 8, 90, 0],
    );
    expect(water.command, 0x77);
    expect(water.payload, [1, 1, 8, 0, 8, 90, 0]);
    final quiet = MoYoungOptions.write(
      option: WatchOption.doNotDisturb,
      values: [22 * 60, 7 * 60 + 30],
    );
    expect(quiet.command, 0x71);
    expect(quiet.payload, [22, 0, 7, 30]);
    expect(
      () => MoYoungOptions.write(
        option: WatchOption.doNotDisturb,
        values: [1440, 0],
      ),
      throwsA(isA<ValidationException>()),
    );
    expect(
      () => MoYoungOptions.write(option: WatchOption.sedentary, values: [256]),
      throwsA(isA<ValidationException>()),
    );
    expect(MoYoungOptions.query(option: WatchOption.profile), isNull);
  });

  test('reads and encodes alarms', () {
    const alarm = WatchAlarm(id: 0, hour: 5, minute: 45, days: 0x3f);
    expect(
      MoYoungOptions.alarms(
        payload: [0x15, 0x04, 1, 0, 1, 2, 5, 0x2d, 0xbc, 5, 0x3f],
      ),
      [alarm],
    );
    expect(
      MoYoungOptions.saveAlarm(
        alarm: alarm,
        now: DateTime(2026, 12, 8),
      ).payload,
      [5, 0, 0, 1, 2, 5, 45, 0, 0, 0x3f],
    );
    // 06:00 has passed at 07:00, so the one-time alarm is dated tomorrow.
    expect(
      MoYoungOptions.saveAlarm(
        alarm: const WatchAlarm(id: 1, hour: 6, minute: 0),
        now: DateTime(2026, 12, 8, 7),
      ).payload,
      [5, 0, 1, 1, 0, 6, 0, 0xbc, 9, 0],
    );
    expect(MoYoungOptions.deleteAlarm(id: 1).payload, [5, 2, 1]);
  });

  test('pads contact fields and keeps a terminating zero', () {
    final write = MoYoungOptions.saveContact(
      contact: const WatchContact(
        id: 2,
        name: 'A very long contact name here',
        number: '123',
      ),
    );
    expect(write.payload, hasLength(49));
    expect(write.payload.sublist(0, 3), [2, 2, 1]);
    expect(write.payload[28], 0);
    expect(write.payload.sublist(29, 33), [0x31, 0x32, 0x33, 0]);
  });

  test('writes only the heart rate intervals the watch keeps', () {
    final write = MoYoungOptions.write(
      option: WatchOption.heartRateInterval,
      values: [4],
    );
    expect(write.command, 0x1f);
    expect(write.payload, [4]);
    expect(
      MoYoungOptions.query(option: WatchOption.heartRateInterval)?.command,
      0x2f,
    );
    // A reply captured from the watch: interval 0 is off.
    expect(_decode(WatchOption.heartRateInterval, [0]), [0]);
    for (final bad in [3, 5, 12]) {
      expect(
        () => MoYoungOptions.write(
          option: WatchOption.heartRateInterval,
          values: [bad],
        ),
        throwsA(isA<ValidationException>()),
      );
    }
  });

  test('moves an unkept interval to the closest kept one', () {
    int near(int code) => WatchOption.nearestHeartRateInterval(code: code);
    expect([near(12), near(5), near(3), near(0), near(4)], [6, 4, 2, 0, 4]);
  });
}
