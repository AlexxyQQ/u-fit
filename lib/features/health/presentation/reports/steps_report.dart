import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../core/presentation/presentation_exports.dart';
import '../../domain/entities/health_day.dart';
import '../../domain/enums/health_section.dart';
import '../bloc/health_report_cubit.dart';
import '../enums/report_style.dart';
import 'health_report.dart';

class StepsReport extends HealthReport {
  const StepsReport();

  @override
  String get title => LocaleKeys.features_health_steps_title.tr();

  @override
  ReportStyle get style => ReportStyle.bars;

  @override
  int get tick => 2000;

  @override
  Color tint({required ColorScheme scheme}) => scheme.primary;

  @override
  HealthSection get section => HealthSection.steps;

  @override
  List<EditField> fields({required HealthDay day}) => [
    EditField(
      id: 'steps',
      label: LocaleKeys.features_health_edit_field_steps.tr(),
      value: day.steps,
      max: 200000,
    ),
    EditField(
      id: 'distance',
      label: LocaleKeys.features_health_edit_field_distance.tr(),
      value: day.distanceMeters,
      max: 500000,
      scale: 1000,
      optional: true,
    ),
  ];

  @override
  HealthDay compose({
    required DateTime date,
    required Map<String, int?> values,
  }) => HealthDay(
    date: date,
    steps: values['steps'],
    distanceMeters: values['distance'],
  );

  @override
  int? value({required HealthDay day}) => day.steps;

  @override
  String show({required int value, required String locale}) =>
      NumberFormat.decimalPattern(locale).format(value);

  @override
  int? goal({required HealthReportState state}) => state.stepGoal;

  @override
  String get ringGlyph => Glyphs.steps;

  @override
  String ringLabel({required int goal, required String locale}) =>
      LocaleKeys.features_health_steps_ring.tr(
        namedArgs: {'goal': goalText(goal: goal, locale: locale)},
      );

  @override
  String axis({required int value, required String locale}) => value == 0
      ? NumberFormat.decimalPattern(locale).format(0)
      : LocaleKeys.features_health_steps_axis.tr(
          namedArgs: {
            'thousands': NumberFormat('0.#', locale).format(value / 1000),
          },
        );

  String activeText({required HealthDay day}) {
    final kcal = day.calories;
    return kcal == null
        ? LocaleKeys.features_health_none.tr()
        : LocaleKeys.features_health_calories_value.tr(
            namedArgs: {'kcal': '$kcal'},
          );
  }

  @override
  List<StatItem> heroStats({
    required HealthDay day,
    required int? goal,
    required String locale,
    required ColorScheme scheme,
  }) {
    final color = tint(scheme: scheme);
    return [
      distanceStat(day: day, locale: locale, tint: color),
      StatItem(
        glyph: Glyphs.flame,
        value: activeText(day: day),
        label: LocaleKeys.features_health_stat_active.tr(),
        tint: color,
      ),
      if (goal != null)
        leftStat(
          value: day.steps ?? 0,
          goal: goal,
          label: LocaleKeys.features_health_steps_toGo.tr(),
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
      StatItem(
        glyph: Glyphs.flame,
        value: activeText(day: day),
        label: LocaleKeys.features_health_stat_active.tr(),
        tint: color,
      ),
      if (goal != null)
        shareStat(
          value: day.steps ?? 0,
          goal: goal,
          locale: locale,
          tint: color,
        ),
    ];
  }
}
