import '../domain/entities/watch_gatt_config.dart';
import '../domain/entities/watch_gatt_ref.dart';
import '../domain/enums/watch_characteristic.dart';

abstract final class WatchGattConstants {
  static const String mainService = '0000feea-0000-1000-8000-00805f9b34fb';
  static const String heartRateService = '0000180d-0000-1000-8000-00805f9b34fb';
  static const String batteryService = '0000180f-0000-1000-8000-00805f9b34fb';
  static const String deviceInfoService =
      '0000180a-0000-1000-8000-00805f9b34fb';

  static const WatchGattConfig config = WatchGattConfig(
    characteristics: {
      WatchCharacteristic.steps: WatchGattRef(
        serviceUuid: mainService,
        characteristicUuid: '0000fee1-0000-1000-8000-00805f9b34fb',
      ),
      WatchCharacteristic.command: WatchGattRef(
        serviceUuid: mainService,
        characteristicUuid: '0000fee2-0000-1000-8000-00805f9b34fb',
      ),
      WatchCharacteristic.notify: WatchGattRef(
        serviceUuid: mainService,
        characteristicUuid: '0000fee3-0000-1000-8000-00805f9b34fb',
      ),
      WatchCharacteristic.fileData: WatchGattRef(
        serviceUuid: mainService,
        characteristicUuid: '0000fee6-0000-1000-8000-00805f9b34fb',
      ),
      WatchCharacteristic.heartRate: WatchGattRef(
        serviceUuid: heartRateService,
        characteristicUuid: '00002a37-0000-1000-8000-00805f9b34fb',
      ),
      WatchCharacteristic.battery: WatchGattRef(
        serviceUuid: batteryService,
        characteristicUuid: '00002a19-0000-1000-8000-00805f9b34fb',
      ),
      WatchCharacteristic.protocolVersion: WatchGattRef(
        serviceUuid: deviceInfoService,
        characteristicUuid: '00002a29-0000-1000-8000-00805f9b34fb',
      ),
    },
    required: {
      WatchCharacteristic.steps,
      WatchCharacteristic.command,
      WatchCharacteristic.notify,
    },
    notifyOnConnect: [
      WatchCharacteristic.notify,
      WatchCharacteristic.heartRate,
      WatchCharacteristic.steps,
    ],
    advertisedServiceUuid: mainService,
    preferredMtu: 512,
  );
}
