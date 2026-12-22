import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../domain/enums/app_permission.dart';

extension PermissionContent on AppPermission {
  IconData get icon => switch (this) {
    AppPermission.notification => Icons.notifications_active_outlined,
    AppPermission.location => Icons.location_on_outlined,
    AppPermission.storage => Icons.folder_outlined,
    AppPermission.camera => Icons.photo_camera_outlined,
    AppPermission.microphone => Icons.mic_none_outlined,
    AppPermission.contacts => Icons.contacts_outlined,
    AppPermission.calendar => Icons.calendar_month_outlined,
    AppPermission.bluetooth => Icons.bluetooth,
    AppPermission.phone => Icons.phone_outlined,
    AppPermission.activityRecognition => Icons.directions_run,
  };

  String get titleKey => 'features.permission.$name.title';
  String get title => titleKey.tr();
  String get messageKey => 'features.permission.$name.message';

  String get reAskTitleKey => 'features.permission.$name.reAskTitle';
  String get reAskMessageKey => 'features.permission.$name.reAskMessage';
}
