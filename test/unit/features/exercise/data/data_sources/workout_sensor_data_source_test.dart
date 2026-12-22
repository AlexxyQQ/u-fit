import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/watch_value.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/watch_characteristic.dart';
import 'package:ultima_companion/core/services/watch_link/domain/watch_transport.dart';
import 'package:ultima_companion/features/exercise/data/data_sources/local/workout_sensor_data_source.dart';

class _MockTransport extends Mock implements IWatchTransport {}

void main() {
  group('parseHeartRate', () {
    test('reads an 8 bit measurement', () {
      expect(WorkoutSensorDataSource.parseHeartRate(bytes: [0, 72]), 72);
    });

    test('reads a 16 bit measurement', () {
      expect(
        WorkoutSensorDataSource.parseHeartRate(bytes: [1, 0x2c, 0x01]),
        300,
      );
    });

    test('ignores truncated frames', () {
      expect(WorkoutSensorDataSource.parseHeartRate(bytes: [0]), isNull);
      expect(WorkoutSensorDataSource.parseHeartRate(bytes: [1, 80]), isNull);
    });
  });

  group('parseSteps', () {
    test('reads a 24 bit little endian total', () {
      expect(
        WorkoutSensorDataSource.parseSteps(bytes: [0x39, 0x30, 0x01, 0, 0, 0]),
        0x013039,
      );
    });

    test('ignores frames shorter than three bytes', () {
      expect(WorkoutSensorDataSource.parseSteps(bytes: [1, 2]), isNull);
    });
  });

  group('streams', () {
    late StreamController<WatchValue> incoming;
    late WorkoutSensorDataSource source;

    setUp(() {
      incoming = StreamController<WatchValue>.broadcast();
      final transport = _MockTransport();
      when(() => transport.incoming).thenAnswer((_) => incoming.stream);
      source = WorkoutSensorDataSource(transport: transport);
    });

    tearDown(() => incoming.close());

    test('heart rates drop zero readings and other characteristics', () async {
      final values = <int>[];
      final subscription = source.heartRates().listen(values.add);
      incoming
        ..add(
          const WatchValue(
            characteristic: WatchCharacteristic.heartRate,
            bytes: [0, 0],
          ),
        )
        ..add(
          const WatchValue(
            characteristic: WatchCharacteristic.heartRate,
            bytes: [0, 88],
          ),
        )
        ..add(
          const WatchValue(
            characteristic: WatchCharacteristic.steps,
            bytes: [1, 0, 0],
          ),
        );
      await Future<void>.delayed(Duration.zero);
      await subscription.cancel();

      expect(values, [88]);
    });

    test('step totals come from the steps characteristic', () async {
      final values = <int>[];
      final subscription = source.stepTotals().listen(values.add);
      incoming
        ..add(
          const WatchValue(
            characteristic: WatchCharacteristic.steps,
            bytes: [10, 0, 0, 0, 0, 0, 0, 0, 0],
          ),
        )
        ..add(
          const WatchValue(
            characteristic: WatchCharacteristic.heartRate,
            bytes: [0, 70],
          ),
        );
      await Future<void>.delayed(Duration.zero);
      await subscription.cancel();

      expect(values, [10]);
    });
  });
}
