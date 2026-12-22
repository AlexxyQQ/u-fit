import 'dart:async';

import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:injectable/injectable.dart';
import 'package:rxdart/rxdart.dart';

import '../../../error/app_exception.dart';
import '../../logger/domain/logger_service.dart';
import '../domain/entities/discovered_watch.dart';
import '../domain/entities/watch_gatt_config.dart';
import '../domain/entities/watch_link_state.dart';
import '../domain/entities/watch_value.dart';
import '../domain/enums/watch_characteristic.dart';
import '../domain/enums/watch_link_status.dart';
import '../domain/watch_transport.dart';

@LazySingleton(as: IWatchTransport)
class FlutterBluePlusWatchTransport implements IWatchTransport {
  FlutterBluePlusWatchTransport({
    required WatchGattConfig config,
    required ILoggerService logger,
  }) : _config = config,
       _logger = logger;

  static const String _name = 'WatchTransport';
  static const Duration _connectTimeout = Duration(seconds: 20);
  static const Duration _adapterTimeout = Duration(seconds: 3);
  static const Duration _discoveryDelay = Duration(milliseconds: 500);
  static const Duration _reconnectDelay = Duration(seconds: 3);
  static const Duration _maxReconnectDelay = Duration(seconds: 30);

  final WatchGattConfig _config;
  final ILoggerService _logger;
  final BehaviorSubject<WatchLinkState> _links = BehaviorSubject.seeded(
    WatchLinkState.disconnected,
  );
  // ignore: close_sinks
  final StreamController<WatchValue> _incoming = StreamController.broadcast();
  final Map<WatchCharacteristic, BluetoothCharacteristic> _characteristics = {};
  final Map<WatchCharacteristic, StreamSubscription<List<int>>> _notifications =
      {};

  StreamSubscription<BluetoothConnectionState>? _connection;
  BluetoothDevice? _device;
  int _session = 0;

  @override
  WatchLinkState get linkState => _links.value;

  @override
  Stream<WatchLinkState> get linkStates => _links.stream.distinct();

  @override
  Stream<WatchValue> get incoming => _incoming.stream;

  @override
  int get mtu => _device?.mtuNow ?? 23;

  @override
  Future<Stream<List<DiscoveredWatch>>> startScan({
    required Duration timeout,
  }) => _translate(
    operation: 'startScan',
    body: () async {
      await _requireAdapterOn();
      final known = await _knownWatches();
      await FlutterBluePlus.startScan(timeout: timeout);
      return FlutterBluePlus.scanResults
          .map((results) => _toWatches(results: results, known: known))
          .takeUntil(FlutterBluePlus.isScanning.where((scanning) => !scanning));
    },
  );

  @override
  Future<void> stopScan() =>
      _translate(operation: 'stopScan', body: FlutterBluePlus.stopScan);

  @override
  Future<void> connect({required String deviceId}) => _translate(
    operation: 'connect',
    body: () async {
      final session = await _begin(deviceId: deviceId);
      final device = _device!;
      try {
        await _requireAdapterOn();
        await _open(device: device, session: session);
        _watchForDrop(device: device, session: session);
      } on Object {
        if (session == _session) {
          await _end();
        }
        rethrow;
      }
    },
  );

  @override
  Future<void> reconnect({required String deviceId}) => _translate(
    operation: 'reconnect',
    body: () async {
      final session = await _begin(deviceId: deviceId);
      unawaited(
        _retry(device: _device!, session: session, delay: Duration.zero),
      );
    },
  );

  @override
  Future<void> disconnect() => _translate(operation: 'disconnect', body: _end);

  @override
  Future<void> write({
    required WatchCharacteristic characteristic,
    required List<int> bytes,
  }) => _translate(
    operation: 'write',
    body: () async {
      final target = _require(characteristic: characteristic);
      await target.write(
        bytes,
        withoutResponse: target.properties.writeWithoutResponse,
      );
    },
  );

  @override
  Future<List<int>> read({required WatchCharacteristic characteristic}) =>
      _translate(
        operation: 'read',
        body: () => _require(characteristic: characteristic).read(),
      );

  @override
  Future<void> subscribe({required WatchCharacteristic characteristic}) =>
      _translate(
        operation: 'subscribe',
        body: () => _listen(characteristic: characteristic),
      );

  @override
  Future<void> requestMtu() => _translate(
    operation: 'requestMtu',
    body: () async {
      final device = _device;
      if (device == null) {
        return;
      }
      try {
        await device.requestMtu(_config.preferredMtu);
      } on FlutterBluePlusException catch (e) {
        _logger.warning('MTU request rejected', error: e, name: _name);
      }
    },
  );

  Future<int> _begin({required String deviceId}) async {
    await _end();
    _device = BluetoothDevice.fromId(deviceId);
    _emit(status: WatchLinkStatus.connecting, deviceId: deviceId);
    return _session;
  }

  Future<void> _end() async {
    _session++;
    final device = _device;
    _device = null;
    await _connection?.cancel();
    _connection = null;
    await _clearChannels();
    if (device == null) {
      _links.add(WatchLinkState.disconnected);
      return;
    }
    _emit(status: WatchLinkStatus.disconnecting, deviceId: device.remoteId.str);
    try {
      await device.disconnect(queue: false);
    } finally {
      _links.add(WatchLinkState.disconnected);
    }
  }

  Future<void> _open({
    required BluetoothDevice device,
    required int session,
  }) async {
    await device.connect(
      license: License.nonprofit,
      timeout: _connectTimeout,
      mtu: null,
    );
    await Future<void>.delayed(_discoveryDelay);
    final services = await device.discoverServices();
    if (session != _session) {
      return;
    }
    await _clearChannels();
    _index(services: services);
    for (final characteristic in _config.notifyOnConnect) {
      if (_characteristics.containsKey(characteristic)) {
        await _listen(characteristic: characteristic);
      }
    }
    if (session != _session) {
      return;
    }
    _emit(status: WatchLinkStatus.connected, deviceId: device.remoteId.str);
  }

  void _watchForDrop({required BluetoothDevice device, required int session}) {
    unawaited(_connection?.cancel());
    _connection = device.connectionState.listen((state) {
      if (session != _session ||
          state != BluetoothConnectionState.disconnected) {
        return;
      }
      unawaited(_connection?.cancel());
      _connection = null;
      _emit(status: WatchLinkStatus.connecting, deviceId: device.remoteId.str);
      unawaited(
        _retry(device: device, session: session, delay: _reconnectDelay),
      );
    });
  }

  Future<void> _retry({
    required BluetoothDevice device,
    required int session,
    required Duration delay,
  }) async {
    var wait = delay;
    while (session == _session) {
      await _clearChannels();
      await Future<void>.delayed(wait);
      if (session != _session) {
        return;
      }
      try {
        await device.disconnect(queue: false);
        await _requireAdapterOn();
        if (session != _session) {
          return;
        }
        await _open(device: device, session: session);
        if (session == _session) {
          _watchForDrop(device: device, session: session);
        }
        return;
      } on Exception catch (e) {
        _logger.warning('Reconnect attempt failed', error: e, name: _name);
        wait = _nextDelay(previous: wait);
      }
    }
  }

  Duration _nextDelay({required Duration previous}) {
    if (previous < _reconnectDelay) {
      return _reconnectDelay;
    }
    final doubled = previous * 2;
    return doubled > _maxReconnectDelay ? _maxReconnectDelay : doubled;
  }

  void _index({required List<BluetoothService> services}) {
    for (final MapEntry(key: characteristic, value: ref)
        in _config.characteristics.entries) {
      final found = services
          .where((service) => service.uuid == Guid(ref.serviceUuid))
          .expand((service) => service.characteristics)
          .where((c) => c.uuid == Guid(ref.characteristicUuid))
          .firstOrNull;
      if (found != null) {
        _characteristics[characteristic] = found;
      } else if (_config.required.contains(characteristic)) {
        throw UnknownException(
          debugMessage: '${ref.characteristicUuid} not found on the device',
        );
      }
    }
  }

  Future<void> _listen({required WatchCharacteristic characteristic}) async {
    final target = _require(characteristic: characteristic, connected: false);
    await _notifications.remove(characteristic)?.cancel();
    _notifications[characteristic] = target.onValueReceived.listen(
      (bytes) => _incoming.add(
        WatchValue(characteristic: characteristic, bytes: bytes),
      ),
    );
    await target.setNotifyValue(true);
  }

  BluetoothCharacteristic _require({
    required WatchCharacteristic characteristic,
    bool connected = true,
  }) {
    final target = _characteristics[characteristic];
    if (target == null || (connected && !linkState.status.isConnected)) {
      throw UnknownException(
        debugMessage: '${characteristic.name} is not available',
      );
    }
    return target;
  }

  Future<void> _clearChannels() async {
    _characteristics.clear();
    final subscriptions = List.of(_notifications.values);
    _notifications.clear();
    for (final subscription in subscriptions) {
      await subscription.cancel();
    }
  }

  Future<BluetoothAdapterState> _adapterState() => FlutterBluePlus.adapterState
      .where((state) => state != BluetoothAdapterState.unknown)
      .first
      .timeout(_adapterTimeout);

  Future<void> _requireAdapterOn() async {
    final state = await _adapterState();
    if (state != BluetoothAdapterState.on) {
      throw UnknownException(debugMessage: 'Bluetooth is ${state.name}');
    }
  }

  Future<List<DiscoveredWatch>> _knownWatches() async {
    final connected = await _devices(
      label: 'Connected devices',
      load: () =>
          FlutterBluePlus.systemDevices([Guid(_config.advertisedServiceUuid)]),
    );
    final bonded = await _devices(
      label: 'Bonded devices',
      load: () => FlutterBluePlus.bondedDevices,
    );
    final connectedIds = {for (final device in connected) device.remoteId.str};
    return [
      for (final device in {...connected, ...bonded})
        DiscoveredWatch(
          id: device.remoteId.str,
          name: device.platformName,
          rssi: 0,
          isCompatible: connectedIds.contains(device.remoteId.str),
          isBonded: true,
        ),
    ];
  }

  Future<List<BluetoothDevice>> _devices({
    required String label,
    required Future<List<BluetoothDevice>> Function() load,
  }) async {
    try {
      return await load();
    } on Exception catch (e) {
      _logger.warning('$label unavailable', error: e, name: _name);
      return const [];
    }
  }

  void _emit({required WatchLinkStatus status, required String deviceId}) =>
      _links.add(WatchLinkState(status: status, deviceId: deviceId));

  List<DiscoveredWatch> _toWatches({
    required List<ScanResult> results,
    required List<DiscoveredWatch> known,
  }) {
    final service = Guid(_config.advertisedServiceUuid);
    final scanned = {for (final result in results) result.device.remoteId.str};
    final watches = [
      for (final result in results)
        DiscoveredWatch(
          id: result.device.remoteId.str,
          name: result.advertisementData.advName.isNotEmpty
              ? result.advertisementData.advName
              : result.device.platformName,
          rssi: result.rssi,
          isCompatible:
              result.advertisementData.serviceData.containsKey(service) ||
              result.advertisementData.serviceUuids.contains(service),
        ),
      ...known.where((watch) => !scanned.contains(watch.id)),
    ];
    int rank(DiscoveredWatch watch) => watch.isCompatible
        ? 0
        : watch.isBonded
        ? 1
        : watch.name.isNotEmpty
        ? 2
        : 3;
    return watches..sort((a, b) {
      final order = rank(a).compareTo(rank(b));
      return order != 0 ? order : b.rssi.compareTo(a.rssi);
    });
  }

  Future<T> _translate<T>({
    required String operation,
    required Future<T> Function() body,
  }) async {
    try {
      return await body();
    } on AppException {
      rethrow;
    } on Exception catch (e, s) {
      _logger.warning(
        '$operation failed',
        error: e,
        stackTrace: s,
        name: _name,
      );
      Error.throwWithStackTrace(
        UnknownException(debugMessage: '$operation failed', cause: e),
        s,
      );
    }
  }
}
