import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../core/presentation/presentation_exports.dart';

enum StressLevel {
  low,
  medium,
  high;

  static const int mediumFrom = 35;
  static const int highFrom = 65;

  static StressLevel of({required int score}) => score < mediumFrom
      ? low
      : score < highFrom
      ? medium
      : high;

  String get label => switch (this) {
    low => LocaleKeys.features_health_stress_low.tr(),
    medium => LocaleKeys.features_health_stress_medium.tr(),
    high => LocaleKeys.features_health_stress_high.tr(),
  };

  Color color({required ColorScheme scheme}) => switch (this) {
    low => scheme.tertiary,
    medium => WatchColors.caution,
    high => scheme.error,
  };
}
