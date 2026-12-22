import 'package:equatable/equatable.dart';

import '../enums/watch_link_status.dart';

class WatchLinkState extends Equatable {
  const WatchLinkState({required this.status, this.deviceId});

  static const WatchLinkState disconnected = WatchLinkState(
    status: WatchLinkStatus.disconnected,
  );

  final WatchLinkStatus status;
  final String? deviceId;

  @override
  List<Object?> get props => [status, deviceId];
}
