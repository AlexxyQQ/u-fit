import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../core/presentation/presentation_exports.dart';
import '../../../../core/services/watch_link/domain/entities/health_records.dart';
import '../../domain/entities/health_day.dart';
import '../../domain/enums/health_section.dart';
import '../bloc/health_report_cubit.dart';
import 'health_report.dart';

class Spo2Report extends HealthReport {
  const Spo2Report();

  static const Color color = Color(0xFF10B981);
  static const int usual = 95;
  static const int floor = 90;

  @override
  String get title => LocaleKeys.features_health_spo2_title.tr();

  @override
  (int, int) get domain => (floor, 100);

  @override
  Color tint({required ColorScheme scheme}) => color;

  @override
  HealthSection get section => HealthSection.oxygen;

  @override
  List<EditField> fields({required HealthDay day}) => [
    EditField(
      id: 'oxygen',
      label: LocaleKeys.features_health_edit_field_oxygen.tr(),
      value: day.oxygen,
      min: 50,
      max: 100,
    ),
  ];

  @override
  HealthDay compose({
    required DateTime date,
    required Map<String, int?> values,
  }) => HealthDay(date: date, oxygen: values['oxygen']);

  @override
  int? value({required HealthDay day}) => day.oxygen;

  @override
  List<SpotReading> readings({required HealthDay day}) => day.oxygenReadings;

  @override
  String show({required int value, required String locale}) =>
      LocaleKeys.features_health_spo2_value.tr(
        namedArgs: {'level': NumberFormat.decimalPattern(locale).format(value)},
      );

  @override
  (int, int)? band({required HealthReportState state}) => (usual, 100);

  @override
  String bandText({required String locale}) =>
      LocaleKeys.features_health_spo2_band.tr();

  @override
  String axis({required int value, required String locale}) =>
      show(value: value, locale: locale);

  @override
  List<StatItem> breakdown({
    required HealthDay day,
    required int? goal,
    required String locale,
    required ColorScheme scheme,
  }) {
    final oxygen = day.oxygen;
    return [
      StatItem(
        glyph: Glyphs.oxygen,
        value: oxygen == null
            ? LocaleKeys.features_health_none.tr()
            : show(value: oxygen, locale: locale),
        label: LocaleKeys.features_health_spo2_title.tr(),
        tint: color,
      ),
    ];
  }
}
