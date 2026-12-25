import 'package:flutter/foundation.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart' show FlutterBluePlus;
import 'package:flutter_blue_plus_platform_interface/flutter_blue_plus_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/core/services/logger/domain/logger_service.dart';
import 'package:ultima_companion/core/services/watch_link/data/flutter_blue_plus_watch_transport.dart';
import 'package:ultima_companion/core/services/watch_link/data/watch_gatt_constants.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/watch_link_status.dart';

import '../../../../helpers/fake_bluetooth_platform.dart';

class _MockLogger extends Mock implements ILoggerService {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeBluetoothPlatform platform;
  late FlutterBluePlusWatchTransport transport;

  setUp(() {
    platform = FakeBluetoothPlatform();
    FlutterBluePlusPlatform.instance = platform;
    transport = FlutterBluePlusWatchTransport(
      config: WatchGattConstants.config,
      logger: _MockLogger(),
    );
  });

  tearDown(() async {
    debugDefaultTargetPlatformOverride = null;
    await transport.disconnect();
    await transport.stopScan();
  });

  Future<void> reconnect() async {
    await FlutterBluePlus.adapterState.first;
    await transport.reconnect(deviceId: 'watch-1');
    await Future<void>.delayed(Duration.zero);
  }

  test('lists a watch that is already connected to the phone', () async {
    platform.connected = [
      BmBluetoothDevice(
        remoteId: const DeviceIdentifier('watch-1'),
        platformName: 'E500',
      ),
    ];

    final scan = await transport.startScan(timeout: const Duration(seconds: 5));
    final watch = (await scan.first).single;

    expect(watch.id, 'watch-1');
    expect(watch.name, 'E500');
    expect(watch.isCompatible, isTrue);
    expect(watch.isBonded, isTrue);
    expect(platform.requestedServices, [Guid(WatchGattConstants.mainService)]);
  });

  test('still scans when the connected lookup fails', () async {
    platform.connectedLookupFails = true;

    final scan = await transport.startScan(timeout: const Duration(seconds: 5));

    expect(await scan.first, isEmpty);
  });

  test('reconnect leaves a pending connect that never times out', () async {
    await reconnect();

    expect(platform.connectRequests.single.autoConnect, isTrue);
    expect(transport.linkState.status, WatchLinkStatus.connecting);
  });

  test('a repeated drop does not queue a second pending connect', () async {
    await reconnect();

    platform.report(id: 'watch-1', state: BmConnectionStateEnum.disconnected);
    await Future<void>.delayed(Duration.zero);

    expect(platform.connectRequests, hasLength(1));
  });

  test('disconnecting stops following the watch', () async {
    await reconnect();

    await transport.disconnect();
    platform.report(id: 'watch-1', state: BmConnectionStateEnum.disconnected);
    await Future<void>.delayed(Duration.zero);

    expect(transport.linkState.status, WatchLinkStatus.disconnected);
    expect(platform.connectRequests, hasLength(1));
  });

  test('opts in to state restoration on iOS', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;

    await transport.startScan(timeout: const Duration(seconds: 5));

    expect(platform.optionRequests.single.restoreState, isTrue);
  });

  test('leaves state restoration off on Android', () async {
    await transport.startScan(timeout: const Duration(seconds: 5));

    expect(platform.optionRequests, isEmpty);
  });
}
