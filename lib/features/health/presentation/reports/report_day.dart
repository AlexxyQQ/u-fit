import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';

import '../../../../config/constants/gen/locale_keys.g.dart';
import '../../domain/entities/health_day.dart';

class ReportDay extends Equatable {
  const ReportDay({required this.date, required this.ago, this.day});

  final DateTime date;
  final int ago;
  final HealthDay? day;

  String label({required String locale}) => switch (ago) {
    0 => LocaleKeys.features_health_today.tr(),
    1 => LocaleKeys.features_health_yesterday.tr(),
    _ => DateFormat.EEEE(locale).format(date),
  };

  String short({required String locale}) => DateFormat.E(locale).format(date);

  @override
  List<Object?> get props => [date, ago, day];
}
