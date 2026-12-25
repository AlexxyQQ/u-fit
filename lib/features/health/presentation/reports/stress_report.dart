import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../core/presentation/presentation_exports.dart';
import '../../../../core/services/watch_link/domain/entities/health_records.dart';
import '../../domain/entities/health_day.dart';
import '../../domain/enums/health_section.dart';
import '../enums/stress_level.dart';
import 'health_report.dart';

class StressReport extends HealthReport {
  const StressReport();

  static const Color color = Color(0xFFE8793E);

  @override
  String get title => LocaleKeys.features_health_stress_title.tr();

  @override
  Color tint({required ColorScheme scheme}) => color;

  @override
  HealthSection get section => HealthSection.stress;

  @override
  List<EditField> fields({required HealthDay day}) => [
    EditField(
      id: 'stress',
      label: LocaleKeys.features_health_edit_field_stress.tr(),
      value: day.stressAverage,
      max: 100,
    ),
  ];

  @override
  HealthDay compose({
    required DateTime date,
    required Map<String, int?> values,
  }) => HealthDay(date: date, stressAverage: values['stress']);

  @override
  int? value({required HealthDay day}) => day.stressAverage;

  @override
  List<SpotReading> readings({required HealthDay day}) => day.stressReadings;

  @override
  String show({required int value, required String locale}) =>
      NumberFormat.decimalPattern(locale).format(value);

  @override
  String rowText({
    required HealthDay day,
    required int value,
    required String locale,
  }) => NumberFormat.decimalPattern(locale).format(value);

  @override
  List<StatItem> breakdown({
    required HealthDay day,
    required int? goal,
    required String locale,
    required ColorScheme scheme,
  }) {
    final score = day.stressAverage;
    return [
      StatItem(
        glyph: Glyphs.stress,
        value: score == null
            ? LocaleKeys.features_health_none.tr()
            : LocaleKeys.features_health_stress_scoreValue.tr(
                namedArgs: {'score': show(value: score, locale: locale)},
              ),
        label: LocaleKeys.features_health_stress_score.tr(),
        tint: color,
      ),
      StatItem(
        glyph: Glyphs.check,
        value: score == null
            ? LocaleKeys.features_health_none.tr()
            : StressLevel.of(score: score).label,
        label: LocaleKeys.features_health_stress_level.tr(),
        tint: color,
      ),
    ];
  }
}
