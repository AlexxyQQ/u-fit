part of 'watch_connection_bloc.dart';

final class WatchConnectionState extends Equatable {
  const WatchConnectionState({
    this.link = WatchLinkState.disconnected,
    this.session = const WatchSessionState(),
    this.isScanning = false,
    this.watches = const [],
    this.remembered,
    this.failedAction,
    this.failure,
    this.backgroundUnrestricted = true,
  });

  final WatchLinkState link;
  final WatchSessionState session;
  final bool isScanning;
  final List<DiscoveredWatch> watches;
  final RememberedWatch? remembered;
  final WatchConnectionAction? failedAction;
  final Failure? failure;

  final bool backgroundUnrestricted;

  bool get isLinkActive => link.status.isActive;

  bool get canConnect => link.status == WatchLinkStatus.disconnected;

  bool get canReconnect => canConnect && remembered != null;

  bool get showsSession =>
      link.status.isActive && session.phase != WatchSessionPhase.disconnected;

  bool get isBusy => showsSession
      ? session.phase.isBusy
      : link.status == WatchLinkStatus.connecting;

  bool get isReady => showsSession && session.phase.isReady;

  List<DiscoveredWatch> get compatibleWatches => [
    ...watches.where((watch) => watch.isCompatible || watch.isBonded),
  ];

  String get setupDetails {
    final battery = session.battery;
    final details =
        sessionError ??
        [
          ?linkedName,
          if (isReady) LocaleKeys.features_watchConnection_paired.tr(),
          if (isReady && battery != null)
            LocaleKeys.features_watchConnection_battery.tr(
              namedArgs: {'level': '$battery'},
            ),
        ].join(' · ');
    return details.isEmpty
        ? LocaleKeys.features_onboarding_watch_none.tr()
        : details;
  }

  String get statusTitle =>
      showsSession ? session.phase.title : link.status.title;

  IconData get statusIcon =>
      showsSession ? session.phase.icon : link.status.icon;

  String? get sessionError => showsSession ? session.error?.message : null;

  String? get watchDetails {
    if (!showsSession) {
      return null;
    }
    final battery = session.battery;
    final details = [
      ?session.firmware,
      ?session.protocolVersion,
      if (battery != null)
        LocaleKeys.features_watchConnection_battery.tr(
          namedArgs: {'level': '$battery'},
        ),
    ];
    return details.isEmpty ? null : details.join(' · ');
  }

  String? get linkedName {
    final id = link.deviceId ?? remembered?.id;
    if (id == null) {
      return null;
    }
    final name = remembered?.id == id
        ? remembered?.name
        : watches.where((watch) => watch.id == id).firstOrNull?.name;
    return name == null || name.isEmpty ? id : name;
  }

  String? get errorMessage => switch (failedAction) {
    null => null,
    WatchConnectionAction.scan =>
      LocaleKeys.features_watchConnection_errors_scan.tr(),
    WatchConnectionAction.connect =>
      LocaleKeys.features_watchConnection_errors_connect.tr(),
    WatchConnectionAction.disconnect =>
      LocaleKeys.features_watchConnection_errors_disconnect.tr(),
  };

  WatchConnectionState copyWith({
    WatchLinkState? link,
    WatchSessionState? session,
    bool? isScanning,
    List<DiscoveredWatch>? watches,
    RememberedWatch? Function()? remembered,
    WatchConnectionAction? Function()? failedAction,
    Failure? Function()? failure,
    bool? backgroundUnrestricted,
  }) => WatchConnectionState(
    link: link ?? this.link,
    session: session ?? this.session,
    isScanning: isScanning ?? this.isScanning,
    watches: watches ?? this.watches,
    remembered: remembered != null ? remembered() : this.remembered,
    failedAction: failedAction != null ? failedAction() : this.failedAction,
    failure: failure != null ? failure() : this.failure,
    backgroundUnrestricted:
        backgroundUnrestricted ?? this.backgroundUnrestricted,
  );

  WatchConnectionState failed({
    required WatchConnectionAction action,
    required Failure failure,
  }) => copyWith(failedAction: () => action, failure: () => failure);

  WatchConnectionState cleared() =>
      copyWith(failedAction: () => null, failure: () => null);

  @override
  List<Object?> get props => [
    link,
    session,
    isScanning,
    watches,
    remembered,
    failedAction,
    failure,
    backgroundUnrestricted,
  ];
}
