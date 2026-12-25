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

  test('reconnect at launch waits for Bluetooth, then connects', () async {
    final platform = FakeBluetoothPlatform()
      ..adapter = BmAdapterStateEnum.unknown;
    FlutterBluePlusPlatform.instance = platform;
    final transport = FlutterBluePlusWatchTransport(
      config: WatchGattConstants.config,
      logger: _MockLogger(),
    );

    await transport.reconnect(deviceId: 'watch-1');
    await Future<void>.delayed(Duration.zero);
    expect(platform.connectRequests, isEmpty);

    platform.reportAdapter(state: BmAdapterStateEnum.on);
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);

    expect(platform.connectRequests.single.autoConnect, isTrue);
    await transport.disconnect();
  });
}
