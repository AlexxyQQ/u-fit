import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/core/error/app_exception.dart';
import 'package:ultima_companion/core/services/watch_link/data/moyoung/moyoung_frame.dart';
import 'package:ultima_companion/core/services/watch_link/data/moyoung/moyoung_health.dart';
import 'package:ultima_companion/core/services/watch_link/data/moyoung/moyoung_session.dart';
import 'package:ultima_companion/core/services/watch_link/data/moyoung/moyoung_watch_protocol.dart';
import 'package:ultima_companion/core/services/watch_link/data/moyoung/moyoung_weather.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/health_records.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/watch_protocol_event.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/watch_weather.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/sleep_stage.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/spot_kind.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/watch_condition.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/watch_media_key.dart';

class _MockSession extends Mock implements MoYoungSession {}

void main() {
  const weather = WatchWeather(
    city: 'Kathmandu',
    condition: WatchCondition.sunny,
    temperature: 20,
    sunrise: 6 * 60 + 42,
    sunset: 17 * 60 + 9,
    days: [
      WatchForecastDay(condition: WatchCondition.rainy, low: -2, high: 10),
    ],
  );

  test('encodes current weather and a seven day forecast', () {
    final frames = MoYoungWeather.encode(weather: weather, fahrenheit: false);
    expect(frames.map((frame) => frame.command), [0x43, 0xb5, 0x42]);
    expect(frames[0].payload, [
      0, 5, 20, //
      0, 32, 0, 32, 0, 32, 0, 32, //
      0, 0x4b, 0, 0x61, 0, 0x74, 0, 0x68,
    ]);
    expect(frames[1].payload.sublist(0, 9), [0, 5, 20, 0, 0, 6, 42, 17, 9]);
    expect(frames[1].payload.sublist(9), 'Kathmandu'.codeUnits);
    expect(frames[2].payload, hasLength(21));
    expect(frames[2].payload.sublist(0, 4), [3, 10, 0xfe, 0]);
  });

  test('converts to Fahrenheit when the watch uses it', () {
    final frames = MoYoungWeather.encode(weather: weather, fahrenheit: true);
    expect(frames[0].payload[2], 68);
  });

  test('keeps sunrise and sunset inside a day', () {
    final frames = MoYoungWeather.encode(
      weather: const WatchWeather(
        city: 'Oslo',
        condition: WatchCondition.sunny,
        temperature: 300,
        sunrise: -5,
        sunset: 99999,
        days: [],
      ),
      fahrenheit: false,
    );
    expect(frames[1].payload.sublist(2, 3), [127]);
    expect(frames[1].payload.sublist(5, 9), [0, 0, 23, 59]);
  });

  test(
    'sends one weather update at a time and skips an identical repeat',
    () async {
      final session = _MockSession();
      final sent = <int>[];
      when(session.requireReady).thenReturn(null);
      when(() => session.connectionGeneration).thenReturn(1);
      when(
        () => session.send(
          command: any(named: 'command'),
          payload: any(named: 'payload'),
        ),
      ).thenAnswer((invocation) async {
        sent.add(invocation.namedArguments[#command] as int);
        await Future<void>.delayed(const Duration(milliseconds: 5));
      });
      final protocol = MoYoungWatchProtocol(session: session);
      await Future.wait([
        protocol.sendWeather(weather: weather, fahrenheit: false),
        protocol.sendWeather(weather: weather, fahrenheit: false),
      ]);
      expect(sent, [0x43, 0xb5, 0x42]);
      when(() => session.connectionGeneration).thenReturn(2);
      await protocol.sendWeather(weather: weather, fahrenheit: false);
      expect(sent, hasLength(6));
    },
  );

  test('refuses weather without a city', () {
    final session = _MockSession();
    when(session.requireReady).thenReturn(null);
    final protocol = MoYoungWatchProtocol(session: session);
    expect(
      protocol.sendWeather(
        weather: const WatchWeather(
          city: ' ',
          condition: WatchCondition.sunny,
          temperature: 1,
          sunrise: 0,
          sunset: 0,
          days: [],
        ),
        fahrenheit: false,
      ),
      throwsA(isA<ValidationException>()),
    );
  });

  test('parses both activity layouts', () {
    expect(
      MoYoungHealth.compactActivity(data: [0x10, 0x27, 0, 0x58, 2, 0, 5, 0, 0]),
      const ActivityTotals(steps: 10000, distanceMeters: 600, calories: 5),
    );
    expect(
      MoYoungHealth.extendedActivity(
        data: [100, 0, 0, 0, 0x50, 0xc3, 0, 0, 0x10, 0x27, 0, 0],
      ),
      const ActivityTotals(steps: 100, calories: 5, distanceMeters: 100),
    );
    expect(MoYoungHealth.compactActivity(data: [1]), isNull);
  });

  test('turns sleep changes into segments across midnight', () {
    const expected = [
      SleepSegment(stage: SleepStage.light, start: 23 * 60 + 30, minutes: 60),
      SleepSegment(stage: SleepStage.deep, start: 30, minutes: 90),
    ];
    expect(
      MoYoungHealth.compactSleep(data: [1, 23, 30, 2, 0, 30, 0, 2, 0]),
      expected,
    );
    List<int> packed(int stage, int hour, int minute) {
      final value = stage | (hour << 4) | (minute << 10);
      return [value & 0xff, value >> 8];
    }

    expect(
      MoYoungHealth.packedSleep(
        data: [...packed(1, 23, 30), ...packed(2, 0, 30), ...packed(0, 2, 0)],
      ),
      expected,
    );
  });

  test('drops impossible heart rates', () {
    expect(MoYoungHealth.heartRate(data: [0, 39, 40, 200, 255]), [
      0,
      0,
      40,
      200,
      0,
    ]);
  });

  // Replies captured from the E500 on 2026-12-07.
  test('reads a stored heart rate and the empty pressure and oxygen lists', () {
    final heart = MoYoungHealth.spot(
      kind: SpotKind.heart,
      data: [0x01, 0x55, 0xcf, 0xf5, 0x10, 0x6b],
    );
    expect(heart, [
      SpotReading(time: DateTime(2026, 12, 3, 12, 53, 35), value: 85),
    ]);
    expect(MoYoungHealth.spot(kind: SpotKind.pressure, data: [0]), isEmpty);
    expect(MoYoungHealth.spot(kind: SpotKind.oxygen, data: [0]), isEmpty);
  });

  test('reads pressure as systolic then diastolic', () {
    expect(
      MoYoungHealth.spot(
        kind: SpotKind.pressure,
        data: [1, 118, 76, 0xcf, 0xf5, 0x10, 0x6b],
      ),
      [
        SpotReading(
          time: DateTime(2026, 12, 3, 12, 53, 35),
          value: 118,
          second: 76,
        ),
      ],
    );
  });

  test('keeps 48 stress scores and drops impossible ones', () {
    expect(
      MoYoungHealth.stress(data: [0x23, 0x21, 0, 101, ...List.filled(50, 7)]),
      [35, 33, 0, 0, ...List.filled(44, 7)],
    );
  });

  test('reads watch buttons', () {
    WatchProtocolEvent? event(int command, [List<int> payload = const []]) =>
        MoYoungWatchProtocol.parseEvent(
          frame: MoYoungFrame(command: command, payload: payload),
        );
    expect(event(0x67, [2]), const WatchMediaKeyPressed(WatchMediaKey.next));
    expect(event(0x67, [3]), const WatchRejectCallRequested());
    expect(event(0x66), const WatchShutterPressed());
    expect(event(0x64), const WatchWeatherRequested());
    expect(event(0x67, [0x0c]), isNull);
  });
}
