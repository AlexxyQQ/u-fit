import '../../domain/entities/health_records.dart';
import '../../domain/enums/sleep_stage.dart';
import '../../domain/enums/spot_kind.dart';
import 'moyoung_commands.dart';

/// Parsers for the history replies. Layouts come from the vendor SDK.
abstract final class MoYoungHealth {
  static const int _minutesPerDay = 24 * 60;

  /// The 9 or 12 byte form: three-byte steps, distance and calories.
  static ActivityTotals? compactActivity({required List<int> data}) {
    if (data.length < 9) {
      return null;
    }
    int u24(int i) => data[i] | (data[i + 1] << 8) | (data[i + 2] << 16);
    return ActivityTotals(
      steps: u24(0),
      distanceMeters: u24(3),
      calories: u24(6),
    );
  }

  /// The extended form: four-byte steps, calories and distance, scaled.
  static ActivityTotals? extendedActivity({required List<int> data}) {
    if (data.length < 12) {
      return null;
    }
    int u32(int i) => MoYoungCommands.readU32le(bytes: data, offset: i);
    return ActivityTotals(
      steps: u32(0),
      calories: u32(4) ~/ 10000,
      distanceMeters: u32(8) ~/ 100,
    );
  }

  /// Three bytes per change: stage, hour, minute.
  static List<SleepSegment> compactSleep({required List<int> data}) => _sleep([
    for (var i = 0; i + 3 <= data.length; i += 3)
      (stage: data[i], at: (data[i + 1] % 24) * 60 + data[i + 2]),
  ]);

  /// Two bytes per change: 4 bits stage, 6 bits hour, 6 bits minute.
  static List<SleepSegment> packedSleep({required List<int> data}) => _sleep([
    for (var i = 0; i + 2 <= data.length; i += 2)
      (
        stage: data[i] & 0x0f,
        at:
            (((data[i] | (data[i + 1] << 8)) >> 4) & 0x3f) * 60 +
            (data[i + 1] >> 2),
      ),
  ]);

  // Each change lasts until the next one, which may be after midnight.
  static List<SleepSegment> _sleep(List<({int stage, int at})> changes) => [
    for (var i = 0; i + 1 < changes.length; i++)
      if (changes[i].stage < SleepStage.values.length)
        SleepSegment(
          stage: SleepStage.values[changes[i].stage],
          start: changes[i].at % _minutesPerDay,
          minutes: (changes[i + 1].at - changes[i].at) % _minutesPerDay,
        ),
  ];

  /// Bytes outside 40 to 200 beats mean no reading.
  static List<int> heartRate({required List<int> data}) => [
    for (final value in data) value >= 40 && value <= 200 ? value : 0,
  ];

  /// One score per half hour; the watch sends 48 and marks none with 0.
  static List<int> stress({required List<int> data}) => [
    for (final value in data.take(48)) value >= 1 && value <= 100 ? value : 0,
  ];

  /// A count byte, then records of value and a time, or systolic, diastolic
  /// and a time for pressure. The time counts seconds from the watch's clock,
  /// which holds the phone's wall clock less eight hours.
  static List<SpotReading> spot({
    required SpotKind kind,
    required List<int> data,
  }) {
    final pressure = kind == SpotKind.pressure;
    final size = pressure ? 6 : 5;
    final readings = <SpotReading>[];
    for (var i = 1; i + size <= data.length; i += size) {
      final at = i + (pressure ? 2 : 1);
      final seconds = MoYoungCommands.readU32le(bytes: data, offset: at);
      if (data[i] == 0 || seconds == 0) {
        continue;
      }
      final wall = DateTime.fromMillisecondsSinceEpoch(
        (seconds + 8 * 3600) * 1000,
        isUtc: true,
      );
      readings.add(
        SpotReading(
          time: DateTime(
            wall.year,
            wall.month,
            wall.day,
            wall.hour,
            wall.minute,
            wall.second,
          ),
          value: data[i],
          second: pressure ? data[i + 1] : 0,
        ),
      );
    }
    return readings;
  }
}
