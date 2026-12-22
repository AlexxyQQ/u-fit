import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ultima_companion/core/error/app_exception.dart';
import 'package:ultima_companion/features/connected_apps/data/data_sources/local/apple_health_data_source.dart';
import 'package:ultima_companion/features/connected_apps/data/data_sources/local/health_connect_data_source.dart';
import 'package:ultima_companion/features/connected_apps/data/data_sources/local/health_csv_exporter.dart';
import 'package:ultima_companion/features/connected_apps/data/helpers/connected_apps_failure_mapper.dart';
import 'package:ultima_companion/features/health/domain/entities/health_day.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('ultima_companion/health_sync_test');
  final calls = <MethodCall>[];

  setUp(() {
    calls.clear();
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  group('AppleHealthDataSource', () {
    test(
      'reports unavailable on non-iOS platforms without calling channel',
      () async {
        final dataSource = AppleHealthDataSource(
          channel: channel,
          isIosPlatform: () => false,
        );

        expect(await dataSource.isAvailable(), isFalse);
        expect(calls, isEmpty);
      },
    );

    test('connects, syncs days, and disconnects on iOS', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            calls.add(call);
            return switch (call.method) {
              'isAppleHealthAvailable' => true,
              'connectAppleHealth' => true,
              'syncAppleHealth' => 1,
              'disconnectAppleHealth' => null,
              _ => null,
            };
          });
      final dataSource = AppleHealthDataSource(
        channel: channel,
        isIosPlatform: () => true,
      );

      expect(await dataSource.isAvailable(), isTrue);
      expect(await dataSource.connect(), isTrue);
      final synced = await dataSource.sync(
        days: [
          HealthDay(
            date: DateTime(2026, 12, 22),
            steps: 8000,
            calories: 350,
            distanceMeters: 6200,
            heartAverage: 72,
          ),
        ],
      );
      expect(synced, 1);
      await dataSource.disconnect();
      expect(calls.map((c) => c.method), [
        'isAppleHealthAvailable',
        'connectAppleHealth',
        'syncAppleHealth',
        'disconnectAppleHealth',
      ]);
    });

    test('maps PlatformException on connect to PermissionException', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (_) async {
            throw PlatformException(code: 'denied', message: 'Denied');
          });
      final dataSource = AppleHealthDataSource(
        channel: channel,
        isIosPlatform: () => true,
      );

      expect(dataSource.connect, throwsA(isA<PermissionException>()));
    });

    test(
      'maps missing HealthKit entitlement to entitlement ValidationException',
      () async {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, (_) async {
              throw PlatformException(
                code: 'healthkit_entitlement',
                message: 'Missing com.apple.developer.healthkit entitlement',
              );
            });
        final dataSource = AppleHealthDataSource(
          channel: channel,
          isIosPlatform: () => true,
        );

        expect(
          dataSource.connect,
          throwsA(
            isA<ValidationException>().having(
              (error) => error.statusCode,
              'statusCode',
              ConnectedAppsFailureMapper.appleHealthEntitlement,
            ),
          ),
        );
      },
    );
  });

  group('HealthConnectDataSource', () {
    test('reports unavailable on non-Android platforms', () async {
      final dataSource = HealthConnectDataSource(
        channel: channel,
        isAndroidPlatform: () => false,
      );

      expect(await dataSource.isAvailable(), isFalse);
    });

    test('connects, syncs days, and disconnects on Android', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            calls.add(call);
            return switch (call.method) {
              'isHealthConnectAvailable' => true,
              'connectHealthConnect' => true,
              'syncHealthConnect' => 1,
              'disconnectHealthConnect' => null,
              _ => null,
            };
          });
      final dataSource = HealthConnectDataSource(
        channel: channel,
        isAndroidPlatform: () => true,
      );

      expect(await dataSource.isAvailable(), isTrue);
      expect(await dataSource.connect(), isTrue);
      final synced = await dataSource.sync(
        days: [
          HealthDay(
            date: DateTime(2026, 12, 22),
            steps: 9000,
            deepMinutes: 90,
            lightMinutes: 240,
            remMinutes: 80,
            sleepStart: 1380,
            sleepEnd: 410,
          ),
        ],
      );
      expect(synced, 1);
      await dataSource.disconnect();
      expect(calls.map((c) => c.method), [
        'isHealthConnectAvailable',
        'connectHealthConnect',
        'syncHealthConnect',
        'disconnectHealthConnect',
      ]);
    });
  });

  group('HealthCsvExporter', () {
    test('encodes health days and writes UTF-8 CSV bytes', () async {
      String? savedName;
      Uint8List? savedBytes;
      final exporter = HealthCsvExporter(
        saveFile: ({required fileName, required bytes}) async {
          savedName = fileName;
          savedBytes = bytes;
          return '/tmp/$fileName';
        },
      );

      final path = await exporter.export(
        days: [
          HealthDay(
            date: DateTime(2026, 12, 22),
            steps: 7500,
            distanceMeters: 5400,
            calories: 310,
            heartAverage: 70,
          ),
        ],
        now: DateTime(2026, 12, 22),
      );

      expect(path, '/tmp/u-fit-health-2026-12-22.csv');
      expect(savedName, 'u-fit-health-2026-12-22.csv');
      final text = utf8.decode(savedBytes!);
      expect(text, startsWith(HealthCsvExporter.header));
      expect(text, contains('2026-12-22,7500,5400,310'));
    });

    test('throws CacheMissException when there are no health days', () async {
      final exporter = HealthCsvExporter(
        saveFile: ({required fileName, required bytes}) async => null,
      );

      expect(
        () => exporter.export(days: const []),
        throwsA(isA<CacheMissException>()),
      );
    });
  });
}
