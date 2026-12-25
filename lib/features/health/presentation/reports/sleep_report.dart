import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../core/presentation/presentation_exports.dart';
import '../../domain/entities/health_day.dart';
import '../../domain/enums/health_section.dart';
import '../bloc/health_report_cubit.dart';
import '../enums/report_style.dart';
import 'health_report.dart';

class SleepReport extends HealthReport {
  const SleepReport();

  static int needHours({required int? age}) => switch (age) {
    final int years when years < 13 => 9,
    final int years when years < 18 => 8,
    _ => 7,
  };

  @override
  String get title => LocaleKeys.features_health_sleep_title.tr();

  @override
  ReportStyle get style => ReportStyle.bars;

  @override
  int get tick => 120;

  @override
  Color tint({required ColorScheme scheme}) => TintColors.sleep;

  @override
  HealthSection get section => HealthSection.sleep;

  @override
  List<EditField> fields({required HealthDay day}) => [
    EditField(
      id: 'deep',
      label: LocaleKeys.features_health_edit_field_deep.tr(),
      value: day.deepMinutes,
      max: 1440,
    ),
    EditField(
      id: 'light',
      label: LocaleKeys.features_health_edit_field_light.tr(),
      value: day.lightMinutes ?? 0,
      max: 1440,
    ),
    EditField(
      id: 'rem',
      label: LocaleKeys.features_health_edit_field_rem.tr(),
      value: day.remMinutes ?? 0,
      max: 1440,
    ),
    EditField(
      id: 'awake',
      label: LocaleKeys.features_health_edit_field_awake.tr(),
      value: day.awakeMinutes,
      max: 1440,
      optional: true,
    ),
    EditField(
      id: 'bedtime',
      label: LocaleKeys.features_health_edit_field_bedtime.tr(),
      value: day.sleepStart,
      optional: true,
      time: true,
    ),
    EditField(
      id: 'wake',
      label: LocaleKeys.features_health_edit_field_wake.tr(),
      value: day.sleepEnd,
      optional: true,
      time: true,
    ),
  ];

  @override
  String? check({required Map<String, int?> values}) {
    if (values['deep']! + values['light']! + values['rem']! > 1440) {
      return LocaleKeys.features_health_edit_error_sleepLong.tr();
    }
    return (values['bedtime'] == null) != (values['wake'] == null)
        ? LocaleKeys.features_health_edit_error_sleepTimes.tr()
        : null;
  }

  @override
  HealthDay compose({
    required DateTime date,
    required Map<String, int?> values,
  }) => HealthDay(
    date: date,
    deepMinutes: values['deep'],
    lightMinutes: values['light'],
    remMinutes: values['rem'],
    awakeMinutes: values['awake'],
    sleepStart: values['bedtime'],
    sleepEnd: values['wake'],
  );

  @override
  int? value({required HealthDay day}) =>
      day.deepMinutes == null ? null : day.sleepMinutes;

  @override
  String show({required int value, required String locale}) => LocaleKeys
      .features_health_sleep_value
      .tr(namedArgs: {'hours': '${value ~/ 60}', 'minutes': '${value % 60}'});

  @override
  int? goal({required HealthReportState state}) =>
      needHours(age: state.age) * 60;

  @override
  String goalText({required int goal, required String locale}) =>
      LocaleKeys.features_health_sleep_goal.tr(
        namedArgs: {
          'hours': NumberFormat.decimalPattern(locale).format(goal / 60),
        },
      );

  @override
  String axis({required int value, required String locale}) => LocaleKeys
      .features_health_sleep_axis
      .tr(namedArgs: {'hours': NumberFormat('0.#', locale).format(value / 60)});

  @override
  List<(String, int, Color)>? stages({
    required HealthDay day,
    required String locale,
  }) {
    if (day.deepMinutes == null) {
      return null;
    }
    final deep = day.deepMinutes ?? 0;
    final light = day.lightMinutes ?? 0;
    final rem = day.remMinutes ?? 0;
    return [
      (
        LocaleKeys.features_health_sleep_stageDeep.tr(
          namedArgs: {'time': show(value: deep, locale: locale)},
        ),
        deep,
        TintColors.deep,
      ),
      (
        LocaleKeys.features_health_sleep_stageLight.tr(
          namedArgs: {'time': show(value: light, locale: locale)},
        ),
        light,
        TintColors.light,
      ),
      (
        LocaleKeys.features_health_sleep_stageRem.tr(
          namedArgs: {'time': show(value: rem, locale: locale)},
        ),
        rem,
        TintColors.rem,
      ),
    ];
  }

  String clock({required int minutes, required String locale}) => DateFormat.jm(
    locale,
  ).format(DateTime(2000, 1, 1, minutes ~/ 60, minutes % 60));

  @override
  List<StatItem> heroStats({
    required HealthDay day,
    required int? goal,
    required String locale,
    required ColorScheme scheme,
  }) {
    final start = day.sleepStart;
    final end = day.sleepEnd;
    return [
      if (start != null)
        StatItem(
          glyph: Glyphs.moon,
          value: clock(minutes: start, locale: locale),
          label: LocaleKeys.features_health_sleep_bedtime.tr(),
          tint: TintColors.sleep,
        ),
      if (end != null)
        StatItem(
          glyph: Glyphs.clock,
          value: clock(minutes: end, locale: locale),
          label: LocaleKeys.features_health_sleep_wake.tr(),
          tint: TintColors.sleep,
        ),
    ];
  }

  @override
  List<StatItem> breakdown({
    required HealthDay day,
    required int? goal,
    required String locale,
    required ColorScheme scheme,
  }) => [
    ...heroStats(day: day, goal: goal, locale: locale, scheme: scheme),
    for (final (minutes, label, color) in [
      (day.deepMinutes, LocaleKeys.features_health_sleep_deep, TintColors.deep),
      (
        day.lightMinutes,
        LocaleKeys.features_health_sleep_light,
        TintColors.light,
      ),
      (day.remMinutes, LocaleKeys.features_health_sleep_rem, TintColors.rem),
    ])
      StatItem(
        glyph: Glyphs.moon,
        value: show(value: minutes ?? 0, locale: locale),
        label: label.tr(),
        tint: color,
      ),
  ];
}
