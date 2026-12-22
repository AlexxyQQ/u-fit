import 'dart:async';

import 'package:geolocator/geolocator.dart';
import 'package:injectable/injectable.dart';

import '../../../../../core/error/app_exception.dart';

@lazySingleton
class DeviceLocationDataSource {
  const DeviceLocationDataSource();

  static const int moveMeters = 5000;
  static const Duration fixLimit = Duration(seconds: 20);

  Future<({double latitude, double longitude})> current() async {
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: fixLimit,
        ),
      );
      return (latitude: position.latitude, longitude: position.longitude);
    } on PermissionDeniedException catch (e) {
      throw PermissionException(debugMessage: 'Location denied', cause: e);
    } on LocationServiceDisabledException catch (e) {
      throw PermissionException(debugMessage: 'Location is off', cause: e);
    } on TimeoutException catch (e) {
      throw RequestTimeoutException(debugMessage: 'No location fix', cause: e);
    }
  }

  Stream<void> moves() => Geolocator.getPositionStream(
    locationSettings: const LocationSettings(
      accuracy: LocationAccuracy.low,
      distanceFilter: moveMeters,
    ),
  ).skip(1).map((_) {});
}
