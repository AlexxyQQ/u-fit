import 'package:easy_localization/easy_localization.dart';

import '../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../core/presentation/design/glyphs.dart';
import '../../domain/enums/sport_kind.dart';

extension SportKindContent on SportKind {
  String get title => switch (this) {
    SportKind.run => LocaleKeys.features_exercise_sports_run_name,
    SportKind.walk => LocaleKeys.features_exercise_sports_walk_name,
    SportKind.swim => LocaleKeys.features_exercise_sports_swim_name,
    SportKind.free => LocaleKeys.features_exercise_sports_free_name,
  }.tr();

  String get short => switch (this) {
    SportKind.run => LocaleKeys.features_exercise_sports_run_short,
    SportKind.walk => LocaleKeys.features_exercise_sports_walk_short,
    SportKind.swim => LocaleKeys.features_exercise_sports_swim_short,
    SportKind.free => LocaleKeys.features_exercise_sports_free_short,
  }.tr();

  String get startLabel => switch (this) {
    SportKind.run => LocaleKeys.features_exercise_sports_run_start,
    SportKind.walk => LocaleKeys.features_exercise_sports_walk_start,
    SportKind.swim => LocaleKeys.features_exercise_sports_swim_start,
    SportKind.free => LocaleKeys.features_exercise_sports_free_start,
  }.tr();

  String get note => switch (this) {
    SportKind.run => LocaleKeys.features_exercise_sports_run_note,
    SportKind.walk => LocaleKeys.features_exercise_sports_walk_note,
    SportKind.swim => LocaleKeys.features_exercise_sports_swim_note,
    SportKind.free => LocaleKeys.features_exercise_sports_free_note,
  }.tr();

  String get glyph => switch (this) {
    SportKind.run => Glyphs.run,
    SportKind.walk => Glyphs.walk,
    SportKind.swim => Glyphs.swim,
    SportKind.free => Glyphs.training,
  };

  String get identifier => switch (this) {
    SportKind.run => 'exercise_sport_run',
    SportKind.walk => 'exercise_sport_walk',
    SportKind.swim => 'exercise_sport_swim',
    SportKind.free => 'exercise_sport_free',
  };
}
