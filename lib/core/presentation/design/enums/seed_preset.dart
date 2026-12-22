import 'package:easy_localization/easy_localization.dart';

import '../../../../config/constants/gen/locale_keys.g.dart';

enum SeedPreset {
  orange(argb: 0xFFFF5522),
  blue(argb: 0xFF3B82F6),
  emerald(argb: 0xFF10D48E),
  violet(argb: 0xFF8B5CF6),
  rose(argb: 0xFFF43F7F),
  citron(argb: 0xFFD4E22B);

  const SeedPreset({required this.argb});

  final int argb;

  String get title => switch (this) {
    orange => LocaleKeys.common_colours_orange,
    blue => LocaleKeys.common_colours_blue,
    emerald => LocaleKeys.common_colours_emerald,
    violet => LocaleKeys.common_colours_violet,
    rose => LocaleKeys.common_colours_rose,
    citron => LocaleKeys.common_colours_citron,
  }.tr();
}
