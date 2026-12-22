import 'dart:ui';

import 'package:easy_localization/easy_localization.dart';

import '../../../../config/constants/gen/locale_keys.g.dart';

/// Mockup `PHOTO_COLOURS`; [rgb565] is how the watch stores the colour.
enum PhotoTextColour {
  white(
    rgb565: 0xffff,
    color: Color(0xffffffff),
    key: LocaleKeys.features_watchFaces_photoStyle_white,
  ),
  black(
    rgb565: 0x0000,
    color: Color(0xff000000),
    key: LocaleKeys.features_watchFaces_photoStyle_black,
  ),
  red(
    rgb565: 0xf800,
    color: Color(0xffff3b30),
    key: LocaleKeys.features_watchFaces_photoStyle_red,
  ),
  green(
    rgb565: 0x07e0,
    color: Color(0xff34c759),
    key: LocaleKeys.features_watchFaces_photoStyle_green,
  ),
  blue(
    rgb565: 0x001f,
    color: Color(0xff0a84ff),
    key: LocaleKeys.features_watchFaces_photoStyle_blue,
  ),
  yellow(
    rgb565: 0xffe0,
    color: Color(0xffffd60a),
    key: LocaleKeys.features_watchFaces_photoStyle_yellow,
  );

  const PhotoTextColour({
    required this.rgb565,
    required this.color,
    required this.key,
  });

  final int rgb565;
  final Color color;
  final String key;

  String get label => key.tr();

  static Color displayOf({required int rgb565}) => values
      .firstWhere((colour) => colour.rgb565 == rgb565, orElse: () => white)
      .color;
}
