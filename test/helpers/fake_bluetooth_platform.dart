import 'dart:async';

import 'package:flutter_blue_plus_platform_interface/flutter_blue_plus_platform_interface.dart';

final class FakeBluetoothPlatform extends FlutterBluePlusPlatform {
  List<BmBluetoothDevice> connected = [];
  bool connectedLookupFails = false;
  List<Guid> requestedServices = [];
  final List<BmConnectRequest> connectRequests = [];
  final List<BmSetOptionsRequest> optionRequests = [];
  final StreamController<BmConnectionStateResponse> _connectionStates =
      StreamController.broadcast();

  BmAdapterStateEnum adapter = BmAdapterStateEnum.on;
  final StreamController<BmBluetoothAdapterState> _adapterStates =
      StreamController.broadcast();

  @override
  Stream<BmBluetoothAdapterState> get onAdapterStateChanged =>
      _adapterStates.stream;

  void reportAdapter({required BmAdapterStateEnum state}) =>
      _adapterStates.add(BmBluetoothAdapterState(adapterState: state));

  @override
  Stream<BmConnectionStateResponse> get onConnectionStateChanged =>
      _connectionStates.stream;

  void report({required String id, required BmConnectionStateEnum state}) =>
      _connectionStates.add(
        BmConnectionStateResponse(
          remoteId: DeviceIdentifier(id),
          connectionState: state,
          disconnectReasonCode: null,
          disconnectReasonString: null,
        ),
      );

  @override
  Future<bool> connect(BmConnectRequest request) async {
    connectRequests.add(request);
    return true;
  }

  @override
  Future<bool> disconnect(BmDisconnectRequest request) async {
    scheduleMicrotask(
      () => report(
        id: request.remoteId.str,
        state: BmConnectionStateEnum.disconnected,
      ),
    );
    return true;
  }

  @override
  Future<BmBluetoothAdapterState> getAdapterState(
    BmBluetoothAdapterStateRequest request,
  ) async => BmBluetoothAdapterState(adapterState: adapter);

  @override
  Future<BmDevicesList> getSystemDevices(BmSystemDevicesRequest request) async {
    requestedServices = request.withServices;
    if (connectedLookupFails) {
      throw Exception('lookup failed');
    }
    return BmDevicesList(devices: connected);
  }

  @override
  Future<BmDevicesList> getBondedDevices(
    BmBondedDevicesRequest request,
  ) async => BmDevicesList(devices: []);

  @override
  Future<bool> startScan(BmScanSettings request) async => true;

  @override
  Future<bool> stopScan(BmStopScanRequest request) async => true;

  @override
  Future<bool> setLogLevel(BmSetLogLevelRequest request) async => true;

  @override
  Future<bool> setOptions(BmSetOptionsRequest request) async {
    optionRequests.add(request);
    return true;
  }
}
