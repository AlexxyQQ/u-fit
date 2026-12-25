import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../core/presentation/presentation_exports.dart';
import '../../../../core/services/watch_link/domain/entities/health_records.dart';
import '../../domain/entities/health_day.dart';
import '../../domain/enums/health_section.dart';
import '../bloc/health_report_cubit.dart';
import '../enums/report_style.dart';

abstract class HealthReport {
  const HealthReport();

  String get title;

  ReportStyle get style => ReportStyle.line;

  int get tick => 1;

  String? get ringGlyph => null;

  (int, int) get domain => (0, 100);

  Color tint({required ColorScheme scheme});

  HealthSection get section;

  List<EditField> fields({required HealthDay day});

  String? check({required Map<String, int?> values}) => null;

  HealthDay compose({
    required DateTime date,
    required Map<String, int?> values,
  });

  int? value({required HealthDay day});

  String show({required int value, required String locale});

  String showDay({
    required HealthDay day,
    required int value,
    required String locale,
  }) => show(value: value, locale: locale);

  String rowText({
    required HealthDay day,
    required int value,
    required String locale,
  }) => showDay(day: day, value: value, locale: locale);

  int? secondValue({required HealthDay day}) => null;

  List<SpotReading> readings({required HealthDay day}) => const [];

  (String, String)? seriesNames({required String locale}) => null;

  Widget? dayPicture({
    required HealthDay day,
    required int value,
    required int? goal,
    required String locale,
    required ColorScheme scheme,
  }) => null;

  int? goal({required HealthReportState state}) => null;

  String goalText({required int goal, required String locale}) =>
      NumberFormat.decimalPattern(locale).format(goal);

  String? ringLabel({required int goal, required String locale}) => null;

  (int, int)? band({required HealthReportState state}) => null;

  String bandText({required String locale}) => '';

  String axis({required int value, required String locale}) =>
      NumberFormat.decimalPattern(locale).format(value);

  List<(String, int, Color)>? stages({
    required HealthDay day,
    required String locale,
  }) => null;

  List<StatItem> heroStats({
    required HealthDay day,
    required int? goal,
    required String locale,
    required ColorScheme scheme,
  }) => const [];

  List<StatItem> breakdown({
    required HealthDay day,
    required int? goal,
    required String locale,
    required ColorScheme scheme,
  });

  String whole({required int? value, required String locale}) => value == null
      ? LocaleKeys.features_health_none.tr()
      : NumberFormat.decimalPattern(locale).format(value);

  StatItem distanceStat({
    required HealthDay day,
    required String locale,
    required Color tint,
  }) {
    final meters = day.distanceMeters;
    return StatItem(
      glyph: Glyphs.route,
      value: meters == null
          ? LocaleKeys.features_health_none.tr()
          : LocaleKeys.features_health_stat_km.tr(
              namedArgs: {
                'km': NumberFormat('0.00', locale).format(meters / 1000),
              },
            ),
      label: LocaleKeys.features_health_stat_distance.tr(),
      tint: tint,
    );
  }

  StatItem shareStat({
    required int value,
    required int goal,
    required String locale,
    required Color tint,
  }) => StatItem(
    glyph: Glyphs.target,
    value: LocaleKeys.features_health_stat_percent.tr(
      namedArgs: {
        'percent': whole(value: (value * 100 / goal).round(), locale: locale),
      },
    ),
    label: LocaleKeys.features_health_stat_ofGoal.tr(),
    tint: tint,
  );

  StatItem leftStat({
    required int value,
    required int goal,
    required String label,
    required String locale,
    required Color tint,
  }) => value >= goal
      ? StatItem(
          glyph: Glyphs.check,
          value: LocaleKeys.features_health_goalMet.tr(),
          label: '',
          tint: tint,
        )
      : StatItem(
          glyph: Glyphs.target,
          value: whole(value: goal - value, locale: locale),
          label: label,
          tint: tint,
        );

  (double, double) scale({required List<int> values, int? goal}) {
    if (style == ReportStyle.bars) {
      final top = [goal ?? 0, ...values].reduce(math.max);
      return (0, (math.max(top, 1) / tick).ceil() * tick.toDouble());
    }
    return (
      [domain.$1, ...values].reduce(math.min).toDouble(),
      [domain.$2, ...values].reduce(math.max).toDouble(),
    );
  }
}
