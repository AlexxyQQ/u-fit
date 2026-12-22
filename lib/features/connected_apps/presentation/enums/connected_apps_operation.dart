import 'package:easy_localization/easy_localization.dart';

import '../../../../config/constants/gen/locale_keys.g.dart';

enum ConnectedAppsOperation {
  loading,
  connecting,
  syncing,
  disconnecting,
  exporting;

  String get label => switch (this) {
    ConnectedAppsOperation.loading =>
      LocaleKeys.features_connectedApps_operations_loading.tr(),
    ConnectedAppsOperation.connecting =>
      LocaleKeys.features_connectedApps_operations_connecting.tr(),
    ConnectedAppsOperation.syncing =>
      LocaleKeys.features_connectedApps_operations_syncing.tr(),
    ConnectedAppsOperation.disconnecting =>
      LocaleKeys.features_connectedApps_operations_disconnecting.tr(),
    ConnectedAppsOperation.exporting =>
      LocaleKeys.features_connectedApps_operations_exporting.tr(),
  };
}
