import 'package:freezed_annotation/freezed_annotation.dart';

import '../enums/connected_app_kind.dart';
import '../enums/connected_app_state.dart';

part 'connected_app_status.freezed.dart';

@freezed
abstract class ConnectedAppStatus with _$ConnectedAppStatus {
  const ConnectedAppStatus._();

  const factory ConnectedAppStatus({
    required ConnectedAppKind kind,
    @Default(ConnectedAppState.disconnected) ConnectedAppState state,
    String? accountLabel,
    DateTime? lastSyncedAt,
    String? detail,
  }) = _ConnectedAppStatus;

  bool get isConnected => state == ConnectedAppState.connected;

  bool get isAvailable => state != ConnectedAppState.unavailable;

  bool get needsSetup => state == ConnectedAppState.needsSetup;
}
