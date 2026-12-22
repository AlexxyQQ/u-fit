import 'package:freezed_annotation/freezed_annotation.dart';

part 'forwarding_settings.freezed.dart';

@freezed
abstract class ForwardingSettings with _$ForwardingSettings {
  const factory ForwardingSettings({
    @Default(true) bool forwardNotifications,
    @Default(true) bool forwardCalls,
    @Default(false) bool hideMessageText,
    // Package name to app name, learned as apps post notifications.
    @Default(<String, String>{}) Map<String, String> apps,
    @Default(<String>{}) Set<String> mutedApps,
  }) = _ForwardingSettings;
}
