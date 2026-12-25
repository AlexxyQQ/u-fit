import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../core/presentation/presentation_exports.dart';
import '../../domain/entities/health_day.dart';
import '../../domain/enums/health_section.dart';
import '../bloc/health_report_cubit.dart';
import '../enums/report_style.dart';
import 'health_report.dart';

class CaloriesReport extends HealthReport {
  const CaloriesReport();

  @override
  String get title => LocaleKeys.features_health_calories_title.tr();

  @override
  ReportStyle get style => ReportStyle.bars;

  @override
  int get tick => 200;

  @override
  Color tint({required ColorScheme scheme}) => TintColors.calories;

  @override
  HealthSection get section => HealthSection.calories;

  @override
  List<EditField> fields({required HealthDay day}) => [
    EditField(
      id: 'calories',
      label: LocaleKeys.features_health_edit_field_calories.tr(),
      value: day.calories,
      max: 20000,
    ),
  ];

  @override
  HealthDay compose({
    required DateTime date,
    required Map<String, int?> values,
  }) => HealthDay(date: date, calories: values['calories']);

  @override
  int? value({required HealthDay day}) => day.calories;

  @override
  String show({required int value, required String locale}) =>
      LocaleKeys.features_health_calories_value.tr(
        namedArgs: {'kcal': NumberFormat.decimalPattern(locale).format(value)},
      );

  @override
  int? goal({required HealthReportState state}) => state.calorieGoal;

  @override
  String goalText({required int goal, required String locale}) =>
      goal.toString();

  @override
  String get ringGlyph => Glyphs.flame;

  @override
  String ringLabel({required int goal, required String locale}) =>
      LocaleKeys.features_health_calories_ring.tr(
        namedArgs: {'goal': goalText(goal: goal, locale: locale)},
      );

  @override
  String axis({required int value, required String locale}) => value.toString();

  @override
  List<StatItem> heroStats({
    required HealthDay day,
    required int? goal,
    required String locale,
    required ColorScheme scheme,
  }) {
    final color = tint(scheme: scheme);
    return [
      StatItem(
        glyph: Glyphs.steps,
        value: whole(value: day.steps, locale: locale),
        label: LocaleKeys.features_health_stat_steps.tr(),
        tint: color,
      ),
      distanceStat(day: day, locale: locale, tint: color),
      if (goal != null)
        leftStat(
          value: day.calories ?? 0,
          goal: goal,
          label: LocaleKeys.features_health_calories_toGo.tr(),
          locale: locale,
          tint: color,
        ),
    ];
  }

  @override
  List<StatItem> breakdown({
    required HealthDay day,
    required int? goal,
    required String locale,
    required ColorScheme scheme,
  }) {
    final color = tint(scheme: scheme);
    return [
      StatItem(
        glyph: Glyphs.steps,
        value: whole(value: day.steps, locale: locale),
        label: LocaleKeys.features_health_stat_steps.tr(),
        tint: color,
      ),
      distanceStat(day: day, locale: locale, tint: color),
      if (goal != null)
        shareStat(
          value: day.calories ?? 0,
          goal: goal,
          locale: locale,
          tint: color,
        ),
    ];
  }
}
