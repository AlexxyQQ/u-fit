import '../../domain/entities/watch_weather.dart';
import 'moyoung_options.dart';

/// Weather frames. The watch shows whatever number it is sent, so the caller
/// says which unit the watch is set to.
abstract final class MoYoungWeather {
  static const int forecastDays = 7;
  static const int _today = 0x43;
  static const int _todayExtended = 0xb5;
  static const int _forecast = 0x42;

  static List<MoYoungWrite> encode({
    required WatchWeather weather,
    required bool fahrenheit,
  }) {
    int degrees(double celsius) =>
        (fahrenheit ? celsius * 9 / 5 + 32 : celsius).round().clamp(-128, 127) &
        0xff;

    final now = [weather.condition.index, degrees(weather.temperature)];
    return [
      (
        command: _today,
        payload: [
          0,
          ...now,
          // The unused lunar date field: four UTF-16 spaces.
          for (var i = 0; i < 4; i++) ...const [0x00, 0x20],
          for (final unit in weather.city.codeUnits.take(4)) ...[
            unit >> 8,
            unit & 0xff,
          ],
        ],
      ),
      (
        command: _todayExtended,
        payload: [
          0,
          ...now,
          0,
          0,
          ..._clockBytes(minutes: weather.sunrise),
          ..._clockBytes(minutes: weather.sunset),
          ...MoYoungOptions.utf8Bytes(text: weather.city, maxBytes: 25),
        ],
      ),
      (
        command: _forecast,
        payload: [
          for (var i = 0; i < forecastDays; i++)
            // High before low: the order the vendor app puts on the wire.
            if (i < weather.days.length) ...[
              weather.days[i].condition.index,
              degrees(weather.days[i].high),
              degrees(weather.days[i].low),
            ] else ...const [0, 0, 0],
        ],
      ),
    ];
  }

  static List<int> _clockBytes({required int minutes}) {
    final day = minutes.clamp(0, 24 * 60 - 1);
    return [day ~/ 60, day % 60];
  }
}
