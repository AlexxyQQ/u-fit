import 'package:easy_localization/easy_localization.dart';

import '../../../../config/constants/gen/locale_keys.g.dart';
import '../../domain/entities/workout.dart';

enum WorkoutSort {
  newest,
  longest,
  farthest,
  calories;

  String get title => switch (this) {
    newest => LocaleKeys.features_exercise_sort_newest,
    longest => LocaleKeys.features_exercise_sort_longest,
    farthest => LocaleKeys.features_exercise_sort_farthest,
    calories => LocaleKeys.features_exercise_sort_calories,
  }.tr();

  String get identifier => 'exercise_sort_$name';

  List<Workout> apply(List<Workout> list) {
    final sorted = List<Workout>.of(list);
    switch (this) {
      case newest:
        sorted.sort((a, b) => b.startedAt.compareTo(a.startedAt));
      case longest:
        sorted.sort((a, b) => b.seconds.compareTo(a.seconds));
      case farthest:
        sorted.sort((a, b) => b.meters.compareTo(a.meters));
      case calories:
        sorted.sort((a, b) => b.calories.compareTo(a.calories));
    }
    return sorted;
  }
}
