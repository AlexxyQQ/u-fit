import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../core/presentation/presentation_exports.dart';
import '../../../../core/services/watch_link/domain/entities/health_records.dart';
import '../../domain/entities/health_day.dart';
import '../../domain/enums/health_section.dart';
import '../bloc/health_report_cubit.dart';
import 'health_report.dart';

class HeartReport extends HealthReport {
  const HeartReport();

  static const int adultAge = 18;
  static const (int, int) restingRange = (60, 100);

  @override
  String get title => LocaleKeys.features_health_heart_title.tr();

  @override
  (int, int) get domain => (40, 120);

  @override
  Color tint({required ColorScheme scheme}) => TintColors.heart;

  @override
  HealthSection get section => HealthSection.heart;

  @override
  List<EditField> fields({required HealthDay day}) => [
    EditField(
      id: 'low',
      label: LocaleKeys.features_health_edit_field_low.tr(),
      value: day.heartLow,
      min: 30,
      max: 250,
    ),
    EditField(
      id: 'average',
      label: LocaleKeys.features_health_edit_field_average.tr(),
      value: day.heartAverage,
      min: 30,
      max: 250,
    ),
    EditField(
      id: 'high',
      label: LocaleKeys.features_health_edit_field_high.tr(),
      value: day.heartHigh,
      min: 30,
      max: 250,
    ),
  ];

  @override
  String? check({required Map<String, int?> values}) =>
      values['low']! <= values['average']! &&
          values['average']! <= values['high']!
      ? null
      : LocaleKeys.features_health_edit_error_heartOrder.tr();

  @override
  HealthDay compose({
    required DateTime date,
    required Map<String, int?> values,
  }) => HealthDay(
    date: date,
    heartLow: values['low'],
    heartAverage: values['average'],
    heartHigh: values['high'],
  );

  @override
  int? value({required HealthDay day}) => day.heartAverage;

  @override
  List<SpotReading> readings({required HealthDay day}) => day.heartReadings;

  @override
  String show({required int value, required String locale}) =>
      LocaleKeys.features_health_heart_value.tr(
        namedArgs: {'bpm': NumberFormat.decimalPattern(locale).format(value)},
      );

  @override
  (int, int)? band({required HealthReportState state}) {
    final age = state.age;
    return age != null && age >= adultAge ? restingRange : null;
  }

  @override
  String bandText({required String locale}) {
    final format = NumberFormat.decimalPattern(locale);
    return LocaleKeys.features_health_heart_band.tr(
      namedArgs: {
        'low': format.format(restingRange.$1),
        'high': format.format(restingRange.$2),
      },
    );
  }

  @override
  List<StatItem> heroStats({
    required HealthDay day,
    required int? goal,
    required String locale,
    required ColorScheme scheme,
  }) {
    final [low, _, high] = breakdown(
      day: day,
      goal: goal,
      locale: locale,
      scheme: scheme,
    );
    return [low, high];
  }

  @override
  List<StatItem> breakdown({
    required HealthDay day,
    required int? goal,
    required String locale,
    required ColorScheme scheme,
  }) => [
    for (final (glyph, bpm, label) in [
      (Glyphs.down, day.heartLow, LocaleKeys.features_health_stat_low),
      (
        Glyphs.average,
        day.heartAverage,
        LocaleKeys.features_health_stat_average,
      ),
      (Glyphs.up, day.heartHigh, LocaleKeys.features_health_stat_high),
    ])
      StatItem(
        glyph: glyph,
        value: bpm == null
            ? LocaleKeys.features_health_none.tr()
            : show(value: bpm, locale: locale),
        label: label.tr(),
        tint: tint(scheme: scheme),
      ),
  ];
}
