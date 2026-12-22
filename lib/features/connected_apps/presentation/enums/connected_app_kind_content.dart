import 'package:easy_localization/easy_localization.dart';

import '../../../../config/constants/gen/locale_keys.g.dart';
import '../../domain/enums/connected_app_kind.dart';

extension ConnectedAppKindContent on ConnectedAppKind {
  String get keySegment => switch (this) {
    ConnectedAppKind.strava => 'strava',
    ConnectedAppKind.appleHealth => 'apple',
    ConnectedAppKind.healthConnect => 'google',
  };

  String get title => switch (this) {
    ConnectedAppKind.strava =>
      LocaleKeys.features_home_settings_appsSection_strava.tr(),
    ConnectedAppKind.appleHealth =>
      LocaleKeys.features_home_settings_appsSection_apple.tr(),
    ConnectedAppKind.healthConnect =>
      LocaleKeys.features_home_settings_appsSection_google.tr(),
  };

  String get note => switch (this) {
    ConnectedAppKind.strava =>
      LocaleKeys.features_home_settings_appsSection_stravaNote.tr(),
    ConnectedAppKind.appleHealth =>
      LocaleKeys.features_home_settings_appsSection_appleNote.tr(),
    ConnectedAppKind.healthConnect =>
      LocaleKeys.features_home_settings_appsSection_googleNote.tr(),
  };
}
