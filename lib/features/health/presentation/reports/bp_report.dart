import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../core/presentation/presentation_exports.dart';
import '../../../../core/services/watch_link/domain/entities/health_records.dart';
import '../../domain/entities/health_day.dart';
import 'health_report.dart';

class BpReport extends HealthReport {
  const BpReport();

  static const Color color = Color(0xFF8B5CF6);

  @override
  String get title => LocaleKeys.features_health_bp_title.tr();

  @override
  (int, int) get domain => (80, 160);

  @override
  Color tint({required ColorScheme scheme}) => color;

  @override
  int? value({required HealthDay day}) => day.systolic;

  @override
  List<SpotReading> readings({required HealthDay day}) => day.pressureReadings;

  @override
  String show({required int value, required String locale}) =>
      LocaleKeys.features_health_bp_value.tr(
        namedArgs: {'level': NumberFormat.decimalPattern(locale).format(value)},
      );

  @override
  int? secondValue({required HealthDay day}) => day.diastolic;

  @override
  (String, String)? seriesNames({required String locale}) => (
    LocaleKeys.features_health_bp_systolic.tr(),
    LocaleKeys.features_health_bp_diastolic.tr(),
  );

  @override
  String showDay({
    required HealthDay day,
    required int value,
    required String locale,
  }) {
    final format = NumberFormat.decimalPattern(locale);
    final diastolic = day.diastolic;
    return diastolic == null
        ? format.format(value)
        : LocaleKeys.features_health_bp_pair.tr(
            namedArgs: {
              'systolic': format.format(value),
              'diastolic': format.format(diastolic),
            },
          );
  }

  @override
  List<StatItem> breakdown({
    required HealthDay day,
    required int? goal,
    required String locale,
    required ColorScheme scheme,
  }) => [
    for (final (glyph, reading, label) in [
      (Glyphs.up, day.systolic, LocaleKeys.features_health_bp_systolic),
      (Glyphs.down, day.diastolic, LocaleKeys.features_health_bp_diastolic),
    ])
      StatItem(
        glyph: glyph,
        value: reading == null
            ? LocaleKeys.features_health_none.tr()
            : show(value: reading, locale: locale),
        label: label.tr(),
        tint: color,
      ),
  ];
}
