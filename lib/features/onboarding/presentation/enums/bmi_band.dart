import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../core/presentation/presentation_exports.dart';

enum BmiBand {
  below(upTo: 18.5),
  healthy(upTo: 25),
  above(upTo: 30),
  wellAbove(upTo: double.infinity);

  const BmiBand({required this.upTo});

  final double upTo;

  static BmiBand of({required double bmi}) =>
      values.firstWhere((band) => bmi < band.upTo);

  String get title => switch (this) {
    below => LocaleKeys.features_onboarding_about_bands_below,
    healthy => LocaleKeys.features_onboarding_about_bands_healthy,
    above => LocaleKeys.features_onboarding_about_bands_above,
    wellAbove => LocaleKeys.features_onboarding_about_bands_wellAbove,
  }.tr();

  StatusTone get tone => switch (this) {
    healthy => StatusTone.success,
    wellAbove => StatusTone.error,
    below || above => StatusTone.warning,
  };

  Color color(ColorScheme scheme) => switch (this) {
    below => scheme.secondary,
    healthy => scheme.tertiary,
    above => WatchColors.caution,
    wellAbove => WatchColors.alert,
  };
}
