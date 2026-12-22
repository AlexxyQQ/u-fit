import 'package:freezed_annotation/freezed_annotation.dart';

import '../enums/connected_app_kind.dart';
import '../enums/connected_app_state.dart';
import 'connected_app_status.dart';

part 'connected_apps_overview.freezed.dart';

@freezed
abstract class ConnectedAppsOverview with _$ConnectedAppsOverview {
  const ConnectedAppsOverview._();

  const factory ConnectedAppsOverview({
    required ConnectedAppStatus strava,
    required ConnectedAppStatus appleHealth,
    required ConnectedAppStatus healthConnect,
  }) = _ConnectedAppsOverview;

  factory ConnectedAppsOverview.initial() => const ConnectedAppsOverview(
    strava: ConnectedAppStatus(kind: ConnectedAppKind.strava),
    appleHealth: ConnectedAppStatus(
      kind: ConnectedAppKind.appleHealth,
      state: ConnectedAppState.unavailable,
    ),
    healthConnect: ConnectedAppStatus(
      kind: ConnectedAppKind.healthConnect,
      state: ConnectedAppState.unavailable,
    ),
  );

  List<ConnectedAppStatus> get all => [strava, appleHealth, healthConnect];

  int get connectedCount => all.where((status) => status.isConnected).length;

  ConnectedAppStatus statusFor({required ConnectedAppKind kind}) =>
      switch (kind) {
        ConnectedAppKind.strava => strava,
        ConnectedAppKind.appleHealth => appleHealth,
        ConnectedAppKind.healthConnect => healthConnect,
      };
}
