import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../config/constants/gen/locale_keys.g.dart';
import '../../domain/enums/test_app_kind.dart';

extension TestAppKindContent on TestAppKind {
  IconData get icon => switch (this) {
    TestAppKind.whatsApp ||
    TestAppKind.messenger => Icons.chat_bubble_outline_rounded,
    TestAppKind.sms => Icons.mail_outline_rounded,
    TestAppKind.other => Icons.notifications_none_rounded,
  };

  String get label => switch (this) {
    TestAppKind.whatsApp => LocaleKeys.features_watchTest_apps_whatsApp.tr(),
    TestAppKind.sms => LocaleKeys.features_watchTest_apps_sms.tr(),
    TestAppKind.messenger => LocaleKeys.features_watchTest_apps_messenger.tr(),
    TestAppKind.other => LocaleKeys.features_watchTest_apps_otherApp.tr(),
  };
}
