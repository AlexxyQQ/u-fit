import 'package:equatable/equatable.dart';

class WatchAlarm extends Equatable {
  const WatchAlarm({
    required this.id,
    required this.hour,
    required this.minute,
    this.enabled = true,
    this.days = 0,
  });

  static const int maxCount = 8;
  static const int everyDay = 0x7f;

  final int id;
  final int hour;
  final int minute;
  final bool enabled;

  /// Weekday bits starting Sunday. Zero rings once.
  final int days;

  WatchAlarm copyWith({int? hour, int? minute, bool? enabled, int? days}) =>
      WatchAlarm(
        id: id,
        hour: hour ?? this.hour,
        minute: minute ?? this.minute,
        enabled: enabled ?? this.enabled,
        days: days ?? this.days,
      );

  @override
  List<Object?> get props => [id, hour, minute, enabled, days];
}
