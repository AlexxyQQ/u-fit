import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';

import '../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../core/presentation/design/enums/status_tone.dart';
import '../../../health/presentation/reports/sleep_report.dart';
import '../enums/about_metric.dart';

class AboutRow extends Equatable {
  const AboutRow({
    required this.metric,
    required this.average,
    required this.low,
    this.high,
  });

  final AboutMetric metric;
  final int average;
  final int low;
  final int? high;

  int get floor => metric == AboutMetric.heart ? 40 : 0;

  int get ceiling => switch (metric) {
    AboutMetric.steps => math.max((low * 1.25).round(), average),
    AboutMetric.sleep => math.max((low * 1.4).round(), average),
    AboutMetric.heart => 120,
  };

  double at(int value) =>
      ((value - floor) / (ceiling - floor)).clamp(0, 1).toDouble();

  StatusTone get tone {
    if (average < low) {
      return metric == AboutMetric.heart ? StatusTone.info : StatusTone.warning;
    }
    return average > (high ?? average) ? StatusTone.error : StatusTone.success;
  }

  String value({required String locale}) => switch (metric) {
    AboutMetric.steps => NumberFormat.decimalPattern(locale).format(average),
    AboutMetric.sleep => const SleepReport().show(
      value: average,
      locale: locale,
    ),
    AboutMetric.heart => LocaleKeys.features_aboutYou_bpm.tr(
      namedArgs: {'value': '$average'},
    ),
  };

  String? get action {
    if (tone == StatusTone.success) {
      return null;
    }
    return switch (metric) {
      AboutMetric.steps => LocaleKeys.features_aboutYou_walk.tr(
        namedArgs: {'minutes': '${((low - average) / 100).ceil()}'},
      ),
      AboutMetric.sleep => LocaleKeys.features_aboutYou_bedEarlier.tr(
        namedArgs: {'minutes': '${low - average}'},
      ),
      AboutMetric.heart =>
        (tone == StatusTone.info
                ? LocaleKeys.features_aboutYou_dizzy
                : LocaleKeys.features_aboutYou_highHeart)
            .tr(),
    };
  }

  @override
  List<Object?> get props => [metric, average, low, high];
}
