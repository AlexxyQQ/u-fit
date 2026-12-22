import 'package:flutter_blue_plus_platform_interface/flutter_blue_plus_platform_interface.dart';

final class FakeBluetoothPlatform extends FlutterBluePlusPlatform {
  List<BmBluetoothDevice> connected = [];
  bool connectedLookupFails = false;
  List<Guid> requestedServices = [];

  @override
  Future<BmBluetoothAdapterState> getAdapterState(
    BmBluetoothAdapterStateRequest request,
  ) async => BmBluetoothAdapterState(adapterState: BmAdapterStateEnum.on);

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
  Future<bool> setOptions(BmSetOptionsRequest request) async => true;
}
