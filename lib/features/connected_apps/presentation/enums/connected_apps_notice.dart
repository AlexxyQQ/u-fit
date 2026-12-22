import 'package:easy_localization/easy_localization.dart';

import '../../../../config/constants/gen/locale_keys.g.dart';

enum ConnectedAppsNotice {
  connected,
  synced,
  disconnected,
  exported;

  String get message => switch (this) {
    ConnectedAppsNotice.connected =>
      LocaleKeys.features_connectedApps_notices_connected.tr(),
    ConnectedAppsNotice.synced =>
      LocaleKeys.features_connectedApps_notices_synced.tr(),
    ConnectedAppsNotice.disconnected =>
      LocaleKeys.features_connectedApps_notices_disconnected.tr(),
    ConnectedAppsNotice.exported =>
      LocaleKeys.features_connectedApps_notices_exported.tr(),
  };
}
