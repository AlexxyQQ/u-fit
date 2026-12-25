import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../bloc/health_report_cubit.dart';
import '../../../reports/report_day.dart';

abstract final class ReportDialogs {
  static Future<Map<String, int?>?> edit({
    required BuildContext context,
    required HealthReportState state,
    required ReportDay record,
  }) {
    final day = record.day;
    if (day == null) {
      return Future.value();
    }
    final locale = Localizations.localeOf(context).toString();
    return ModalService.showSheet<Map<String, int?>>(
      context: context,
      builder: (_) => ValueEditSheet(
        identifier: 'health_edit',
        title: LocaleKeys.features_health_edit_editTitle.tr(
          namedArgs: {
            'metric': state.report.title,
            'day': record.label(locale: locale),
          },
        ),
        note: LocaleKeys.features_health_edit_note.tr(),
        fields: state.report.fields(day: day),
        check: (values) => state.report.check(values: values),
      ),
    );
  }

  static Future<bool> confirmMetric({
    required BuildContext context,
    required HealthReportState state,
    required ReportDay record,
  }) {
    final namedArgs = {
      'metric': state.report.title,
      'day': record.label(locale: Localizations.localeOf(context).toString()),
    };
    return ModalService.confirm(
      context: context,
      identifier: 'health_delete_metric',
      title: LocaleKeys.features_health_edit_confirmMetricTitle.tr(
        namedArgs: namedArgs,
      ),
      message: LocaleKeys.features_health_edit_confirmMetricBody.tr(),
      confirmLabel: LocaleKeys.common_words_delete.tr(),
    );
  }

  static Future<bool> confirmDay({
    required BuildContext context,
    required ReportDay record,
  }) => ModalService.confirm(
    context: context,
    identifier: 'health_delete_day',
    title: LocaleKeys.features_health_edit_confirmDayTitle.tr(
      namedArgs: {
        'day': record.label(locale: Localizations.localeOf(context).toString()),
      },
    ),
    message: LocaleKeys.features_health_edit_confirmDayBody.tr(),
    confirmLabel: LocaleKeys.features_health_edit_deleteDay.tr(),
  );
}
