import 'package:easy_localization/easy_localization.dart';

import '../../../../config/constants/gen/locale_keys.g.dart';

enum ReportSort {
  newest,
  oldest,
  highest,
  lowest;

  String get title => switch (this) {
    newest => LocaleKeys.features_health_sort_newest,
    oldest => LocaleKeys.features_health_sort_oldest,
    highest => LocaleKeys.features_health_sort_highest,
    lowest => LocaleKeys.features_health_sort_lowest,
  }.tr();

  String get identifier => 'health_sort_$name';
}
