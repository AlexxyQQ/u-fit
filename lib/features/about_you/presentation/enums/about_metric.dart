import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../core/presentation/design/tint_colors.dart';

enum AboutMetric {
  steps,
  sleep,
  heart;

  String get title => switch (this) {
    steps => LocaleKeys.features_aboutYou_steps,
    sleep => LocaleKeys.features_aboutYou_sleep,
    heart => LocaleKeys.features_aboutYou_restingHeartRate,
  }.tr();

  IconData get icon => switch (this) {
    steps => Icons.directions_walk_rounded,
    sleep => Icons.bedtime_outlined,
    heart => Icons.favorite_outline,
  };

  Color tint(ColorScheme scheme) => switch (this) {
    steps => scheme.primary,
    sleep => TintColors.sleep,
    heart => TintColors.heart,
  };
}
