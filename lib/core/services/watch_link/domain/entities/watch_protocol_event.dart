import 'package:equatable/equatable.dart';

import '../enums/watch_media_key.dart';

sealed class WatchProtocolEvent extends Equatable {
  const WatchProtocolEvent();

  @override
  List<Object?> get props => [];
}

final class WatchRejectCallRequested extends WatchProtocolEvent {
  const WatchRejectCallRequested();
}

final class WatchCallerNameRequested extends WatchProtocolEvent {
  const WatchCallerNameRequested(this.number);

  final String number;

  @override
  List<Object?> get props => [number];
}

final class WatchMediaKeyPressed extends WatchProtocolEvent {
  const WatchMediaKeyPressed(this.key);

  final WatchMediaKey key;

  @override
  List<Object?> get props => [key];
}

final class WatchShutterPressed extends WatchProtocolEvent {
  const WatchShutterPressed();
}

final class WatchWeatherRequested extends WatchProtocolEvent {
  const WatchWeatherRequested();
}
