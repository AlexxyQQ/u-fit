import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../core/services/watch_link/domain/enums/watch_log_kind.dart';

extension WatchLogKindContent on WatchLogKind {
  String get label => switch (this) {
    WatchLogKind.sent => LocaleKeys.features_watchTest_logKinds_sent.tr(),
    WatchLogKind.received =>
      LocaleKeys.features_watchTest_logKinds_received.tr(),
    WatchLogKind.unknown => LocaleKeys.features_watchTest_logKinds_unknown.tr(),
    WatchLogKind.info => LocaleKeys.features_watchTest_logKinds_info.tr(),
    WatchLogKind.error => LocaleKeys.features_watchTest_logKinds_error.tr(),
  };

  IconData get icon => switch (this) {
    WatchLogKind.sent => Icons.north_east_rounded,
    WatchLogKind.received => Icons.south_west_rounded,
    WatchLogKind.unknown => Icons.question_mark_rounded,
    WatchLogKind.info => Icons.info_outline_rounded,
    WatchLogKind.error => Icons.priority_high_rounded,
  };

  Color tint(ColorScheme colors) => switch (this) {
    WatchLogKind.sent => colors.primary,
    WatchLogKind.received => colors.secondary,
    WatchLogKind.unknown => colors.tertiary,
    WatchLogKind.info => colors.onSurfaceVariant,
    WatchLogKind.error => colors.error,
  };
}
