import 'package:easy_localization/easy_localization.dart';

import '../../../../config/constants/gen/locale_keys.g.dart';

enum PressureLevel {
  normal,
  raised,
  high;

  static const int raisedSystolic = 120;
  static const int highSystolic = 130;
  static const int highDiastolic = 80;

  static PressureLevel of({required int systolic, int? diastolic}) =>
      (diastolic ?? 0) >= highDiastolic || systolic >= highSystolic
      ? high
      : systolic >= raisedSystolic
      ? raised
      : normal;

  String get label => switch (this) {
    normal => LocaleKeys.features_health_bp_normal.tr(),
    raised => LocaleKeys.features_health_bp_raised.tr(),
    high => LocaleKeys.features_health_bp_askDoctor.tr(),
  };
}
