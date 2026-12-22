import 'package:easy_localization/easy_localization.dart';

import '../../../../config/constants/gen/locale_keys.g.dart';

/// What the photo face prints above or below the time. The index is the value
/// the watch expects.
enum PhotoLine {
  none(key: LocaleKeys.features_watchFaces_photoStyle_none),
  date(key: LocaleKeys.features_watchFaces_photoStyle_date),
  sleep(key: LocaleKeys.features_watchFaces_photoStyle_sleep),
  heartRate(key: LocaleKeys.features_watchFaces_photoStyle_heartRate),
  steps(key: LocaleKeys.features_watchFaces_photoStyle_steps),
  calories(key: LocaleKeys.features_watchFaces_photoStyle_calories),
  distance(key: LocaleKeys.features_watchFaces_photoStyle_distance);

  const PhotoLine({required this.key});

  final String key;

  String get label => key.tr();

  /// Null for a value this app does not know, so the row can show it blank.
  static PhotoLine? of({required int value}) =>
      value >= 0 && value < values.length ? values[value] : null;
}
