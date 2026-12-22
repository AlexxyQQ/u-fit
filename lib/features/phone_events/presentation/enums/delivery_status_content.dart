import 'package:easy_localization/easy_localization.dart';

import '../../../../config/constants/gen/locale_keys.g.dart';
import '../../domain/enums/delivery_status.dart';

extension DeliveryStatusContent on DeliveryStatus {
  String get title => switch (this) {
    DeliveryStatus.forwarded =>
      LocaleKeys.features_phoneEvents_delivery_forwarded,
    DeliveryStatus.skipped => LocaleKeys.features_phoneEvents_delivery_skipped,
    DeliveryStatus.failed => LocaleKeys.features_phoneEvents_delivery_failed,
  }.tr();
}
