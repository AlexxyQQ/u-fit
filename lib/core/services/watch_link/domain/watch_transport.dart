import 'entities/discovered_watch.dart';
import 'entities/watch_link_state.dart';
import 'entities/watch_value.dart';
import 'enums/watch_characteristic.dart';

abstract interface class IWatchTransport {
  Future<Stream<List<DiscoveredWatch>>> startScan({required Duration timeout});

  Future<void> stopScan();

  WatchLinkState get linkState;

  Stream<WatchLinkState> get linkStates;

  Future<void> connect({required String deviceId});

  Future<void> reconnect({required String deviceId});

  Future<void> disconnect();

  Future<void> write({
    required WatchCharacteristic characteristic,
    required List<int> bytes,
  });

  Future<List<int>> read({required WatchCharacteristic characteristic});

  Future<void> subscribe({required WatchCharacteristic characteristic});

  Future<void> requestMtu();

  Stream<WatchValue> get incoming;

  int get mtu;
}
