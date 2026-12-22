part of 'phone_events_bloc.dart';

sealed class PhoneEventsEvent extends Equatable {
  const PhoneEventsEvent();

  @override
  List<Object?> get props => [];
}

final class PhoneEventsStarted extends PhoneEventsEvent {
  const PhoneEventsStarted();
}

final class PhoneEventsAccessChecked extends PhoneEventsEvent {
  const PhoneEventsAccessChecked();
}

final class PhoneEventsAccessRequested extends PhoneEventsEvent {
  const PhoneEventsAccessRequested();
}

final class PhoneEventsSettingsChanged extends PhoneEventsEvent {
  const PhoneEventsSettingsChanged({
    this.forwardNotifications,
    this.forwardCalls,
    this.hideMessageText,
    this.app,
  });

  final bool? forwardNotifications;
  final bool? forwardCalls;
  final bool? hideMessageText;

  /// Package name whose forwarding is switched on or off.
  final String? app;

  @override
  List<Object?> get props => [
    forwardNotifications,
    forwardCalls,
    hideMessageText,
    app,
  ];
}

final class PhoneEventsHistoryCleared extends PhoneEventsEvent {
  const PhoneEventsHistoryCleared();
}

final class _PhoneNotificationCaptured extends PhoneEventsEvent {
  const _PhoneNotificationCaptured(this.notification);

  final CapturedNotification notification;

  @override
  List<Object?> get props => [notification];
}

final class _PhoneCallChanged extends PhoneEventsEvent {
  const _PhoneCallChanged(this.call);

  final PhoneCall call;

  @override
  List<Object?> get props => [call];
}

final class _PhoneWatchEventReceived extends PhoneEventsEvent {
  const _PhoneWatchEventReceived(this.event);

  final WatchProtocolEvent event;

  @override
  List<Object?> get props => [event];
}
