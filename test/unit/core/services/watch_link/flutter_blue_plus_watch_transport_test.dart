import 'package:flutter_blue_plus_platform_interface/flutter_blue_plus_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/core/services/logger/domain/logger_service.dart';
import 'package:ultima_companion/core/services/watch_link/data/flutter_blue_plus_watch_transport.dart';
import 'package:ultima_companion/core/services/watch_link/data/watch_gatt_constants.dart';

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

  tearDown(() => transport.stopScan());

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
}
