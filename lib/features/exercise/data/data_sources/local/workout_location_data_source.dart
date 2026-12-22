import 'dart:async';

import 'package:geolocator/geolocator.dart';
import 'package:injectable/injectable.dart';

import '../../../../../core/error/app_exception.dart';
import '../../../domain/entities/route_point.dart';

@lazySingleton
class WorkoutLocationDataSource {
  const WorkoutLocationDataSource();

  static const int distanceFilterMeters = 5;
  static const double maxAccuracyMeters = 30;

  Stream<RoutePoint> track() async* {
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw const PermissionException(debugMessage: 'Location denied');
      }
      yield* Geolocator.getPositionStream(
            locationSettings: const LocationSettings(
              distanceFilter: distanceFilterMeters,
            ),
          )
          .where((position) => position.accuracy <= maxAccuracyMeters)
          .map(
            (position) => RoutePoint(
              latitude: position.latitude,
              longitude: position.longitude,
              time: position.timestamp,
            ),
          );
    } on PermissionDeniedException catch (e) {
      throw PermissionException(debugMessage: 'Location denied', cause: e);
    } on LocationServiceDisabledException catch (e) {
      throw PermissionException(debugMessage: 'Location is off', cause: e);
    }
  }
}
