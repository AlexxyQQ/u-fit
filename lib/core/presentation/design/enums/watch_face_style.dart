import 'dart:ui';

import 'package:easy_localization/easy_localization.dart';

import '../../../../config/constants/gen/locale_keys.g.dart';

enum WatchFaceStyle {
  rotary(clock: Offset(100, 100), digitHeight: 24),
  braun(clock: Offset(100, 100), digitHeight: 34),
  orbit(clock: Offset(100, 100), digitHeight: 24),
  pill(clock: Offset(100, 64), digitHeight: 24),
  radar(clock: Offset(100, 100), digitHeight: 30),
  pebble(clock: Offset(100, 100), digitHeight: 34);

  const WatchFaceStyle({required this.clock, required this.digitHeight});

  final Offset clock;
  final double digitHeight;

  String get title => switch (this) {
    rotary => LocaleKeys.common_faces_rotary,
    braun => LocaleKeys.common_faces_braun,
    orbit => LocaleKeys.common_faces_orbit,
    pill => LocaleKeys.common_faces_pill,
    radar => LocaleKeys.common_faces_radar,
    pebble => LocaleKeys.common_faces_pebble,
  }.tr();
}
