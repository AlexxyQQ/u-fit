import 'package:freezed_annotation/freezed_annotation.dart';

import '../enums/delivery_status.dart';
import '../enums/phone_event_kind.dart';

part 'phone_event_entry.freezed.dart';

@freezed
abstract class PhoneEventEntry with _$PhoneEventEntry {
  const factory PhoneEventEntry({
    required PhoneEventKind kind,
    required String title,
    required String body,
    required DateTime at,
    required DeliveryStatus delivery,
    @Default('') String appName,
  }) = _PhoneEventEntry;
}
