import 'package:equatable/equatable.dart';

import '../enums/watch_characteristic.dart';
import 'watch_gatt_ref.dart';

class WatchGattConfig extends Equatable {
  const WatchGattConfig({
    required this.characteristics,
    required this.required,
    required this.notifyOnConnect,
    required this.advertisedServiceUuid,
    required this.preferredMtu,
  });

  final Map<WatchCharacteristic, WatchGattRef> characteristics;
  final Set<WatchCharacteristic> required;
  final List<WatchCharacteristic> notifyOnConnect;
  final String advertisedServiceUuid;
  final int preferredMtu;

  @override
  List<Object?> get props => [
    characteristics,
    required,
    notifyOnConnect,
    advertisedServiceUuid,
    preferredMtu,
  ];
}
