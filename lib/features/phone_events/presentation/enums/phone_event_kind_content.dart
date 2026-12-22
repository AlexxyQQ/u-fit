import 'package:easy_localization/easy_localization.dart';

import '../../../../config/constants/gen/locale_keys.g.dart';
import '../../domain/enums/phone_event_kind.dart';

extension PhoneEventKindContent on PhoneEventKind {
  String get label => switch (this) {
    PhoneEventKind.notification => LocaleKeys.features_phoneEvents_notification,
    PhoneEventKind.call => LocaleKeys.features_phoneEvents_incomingCall,
    PhoneEventKind.missedCall => LocaleKeys.features_phoneEvents_missedCall,
  }.tr();

  String source({required String appName}) =>
      this == PhoneEventKind.notification && appName.isNotEmpty
      ? appName
      : label;
}
