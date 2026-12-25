part of 'watch_connection_bloc.dart';

sealed class WatchConnectionEvent extends Equatable {
  const WatchConnectionEvent();

  @override
  List<Object?> get props => [];
}

final class WatchConnectionStarted extends WatchConnectionEvent {
  const WatchConnectionStarted();
}

final class WatchScanStarted extends WatchConnectionEvent {
  const WatchScanStarted();
}

final class WatchScanStopped extends WatchConnectionEvent {
  const WatchScanStopped();
}

final class WatchConnectRequested extends WatchConnectionEvent {
  const WatchConnectRequested({required this.id, required this.name});

  final String id;
  final String name;

  @override
  List<Object?> get props => [id, name];
}

final class WatchDisconnectRequested extends WatchConnectionEvent {
  const WatchDisconnectRequested();
}

final class WatchForgetRequested extends WatchConnectionEvent {
  const WatchForgetRequested();
}

final class WatchBackgroundChecked extends WatchConnectionEvent {
  const WatchBackgroundChecked();
}

final class WatchBackgroundRequested extends WatchConnectionEvent {
  const WatchBackgroundRequested();
}
