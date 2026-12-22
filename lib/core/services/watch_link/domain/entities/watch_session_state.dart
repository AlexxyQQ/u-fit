import 'package:equatable/equatable.dart';

import '../enums/watch_session_error.dart';
import '../enums/watch_session_phase.dart';

class WatchSessionState extends Equatable {
  const WatchSessionState({
    this.phase = WatchSessionPhase.disconnected,
    this.error,
    this.protocolVersion,
    this.firmware,
    this.battery,
    this.mtu,
  });

  final WatchSessionPhase phase;
  final WatchSessionError? error;
  final String? protocolVersion;
  final String? firmware;
  final int? battery;
  final int? mtu;

  WatchSessionState copyWith({
    WatchSessionPhase? phase,
    String? protocolVersion,
    String? firmware,
    int? battery,
    int? mtu,
  }) => WatchSessionState(
    phase: phase ?? this.phase,
    error: error,
    protocolVersion: protocolVersion ?? this.protocolVersion,
    firmware: firmware ?? this.firmware,
    battery: battery ?? this.battery,
    mtu: mtu ?? this.mtu,
  );

  WatchSessionState failed({required WatchSessionError reason}) =>
      WatchSessionState(
        phase: WatchSessionPhase.failed,
        error: reason,
        protocolVersion: protocolVersion,
        firmware: firmware,
        battery: battery,
        mtu: mtu,
      );

  @override
  List<Object?> get props => [
    phase,
    error,
    protocolVersion,
    firmware,
    battery,
    mtu,
  ];
}
