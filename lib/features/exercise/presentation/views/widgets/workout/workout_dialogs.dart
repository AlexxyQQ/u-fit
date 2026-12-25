import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../../domain/entities/workout.dart';
import '../../../../domain/enums/distance_unit.dart';
import '../../../enums/sport_kind_content.dart';
import '../../../extensions/workout_text.dart';
import '../../../models/workout_edit_form.dart';

abstract final class WorkoutDialogs {
  static Future<Workout?> edit({
    required BuildContext context,
    required Workout workout,
    required DistanceUnit unit,
  }) async {
    final form = WorkoutEditForm(workout: workout, unit: unit);
    final values = await ModalService.showSheet<Map<String, int?>>(
      context: context,
      builder: (_) => ValueEditSheet(
        identifier: 'workout_edit',
        title: LocaleKeys.features_exercise_manage_editTitle.tr(),
        fields: form.fields,
        check: form.check,
      ),
    );
    return values == null ? null : form.apply(values);
  }

  static Future<bool> confirmDelete({
    required BuildContext context,
    required Workout workout,
  }) => ModalService.confirm(
    context: context,
    identifier: 'workout_delete',
    title: LocaleKeys.features_exercise_manage_deleteTitle.tr(),
    message: LocaleKeys.features_exercise_manage_deleteBody.tr(
      namedArgs: {
        'sport': workout.sport.title,
        'when': WorkoutText.when(
          at: workout.startedAt,
          now: DateTime.now(),
          locale: Localizations.localeOf(context).toString(),
        ),
      },
    ),
    confirmLabel: LocaleKeys.common_words_delete.tr(),
  );
}
