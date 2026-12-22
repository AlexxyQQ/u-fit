import 'package:easy_localization/easy_localization.dart';

import '../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../core/presentation/design/enums/heart_zone.dart';

extension HeartZoneContent on HeartZone {
  static const int highestBase = 220;
  static const double scaleFloor = 0.5;

  String get title => switch (this) {
    HeartZone.warmUp => LocaleKeys.features_exercise_zones_warmUp,
    HeartZone.fatBurn => LocaleKeys.features_exercise_zones_fatBurn,
    HeartZone.aerobic => LocaleKeys.features_exercise_zones_aerobic,
    HeartZone.hard => LocaleKeys.features_exercise_zones_hard,
    HeartZone.maximum => LocaleKeys.features_exercise_zones_maximum,
  }.tr();

  int get number => index + 1;

  static HeartZone fromHeartRate({required int bpm, required int age}) {
    final share = bpm / (highestBase - age);
    final passed = HeartZone.values
        .where((zone) => zone != HeartZone.maximum && share >= zone.share)
        .length;
    return HeartZone.values[passed];
  }

  static double position({required int bpm, required int age}) =>
      ((bpm / (highestBase - age) - scaleFloor) / scaleFloor)
          .clamp(0.0, 1.0)
          .toDouble();
}
