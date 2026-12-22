import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../core/services/watch_link/domain/enums/watch_link_status.dart';

extension WatchLinkContent on WatchLinkStatus {
  IconData get icon => switch (this) {
    WatchLinkStatus.disconnected => Icons.bluetooth_disabled,
    WatchLinkStatus.connecting => Icons.bluetooth_searching,
    WatchLinkStatus.connected => Icons.bluetooth_connected,
    WatchLinkStatus.disconnecting => Icons.bluetooth,
  };

  String get title => switch (this) {
    WatchLinkStatus.disconnected =>
      LocaleKeys.features_watchConnection_status_disconnected.tr(),
    WatchLinkStatus.connecting =>
      LocaleKeys.features_watchConnection_status_connecting.tr(),
    WatchLinkStatus.connected =>
      LocaleKeys.features_watchConnection_status_connected.tr(),
    WatchLinkStatus.disconnecting =>
      LocaleKeys.features_watchConnection_status_disconnecting.tr(),
  };
}
