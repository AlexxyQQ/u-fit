import 'package:permission_handler/permission_handler.dart';

import '../../domain/enums/app_permission.dart';

abstract final class PlatformPermissions {
  static List<List<Permission>> alternativesFor({
    required AppPermission permission,
    required bool isAndroid,
  }) => switch (permission) {
    AppPermission.notification => const [
      [Permission.notification],
    ],
    AppPermission.location => const [
      [Permission.locationWhenInUse],
    ],
    AppPermission.storage =>
      isAndroid
          ? const [
              [Permission.storage],
              [Permission.photos, Permission.videos, Permission.audio],
            ]
          : const [
              [Permission.photos],
            ],
    AppPermission.camera => const [
      [Permission.camera],
    ],
    AppPermission.microphone => const [
      [Permission.microphone],
    ],
    AppPermission.contacts => const [
      [Permission.contacts],
    ],
    AppPermission.calendar => const [
      [Permission.calendarFullAccess],
    ],
    AppPermission.bluetooth =>
      isAndroid
          ? const [
              [Permission.bluetooth],
              [Permission.bluetoothScan, Permission.bluetoothConnect],
            ]
          : const [
              [Permission.bluetooth],
            ],
    AppPermission.phone => const [
      [Permission.phone],
    ],
    AppPermission.activityRecognition => const [
      [Permission.activityRecognition],
    ],
  };
}
