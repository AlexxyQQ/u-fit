part of 'watch_test_bloc.dart';

sealed class WatchTestEvent extends Equatable {
  const WatchTestEvent();

  @override
  List<Object?> get props => [];
}

final class WatchTestStarted extends WatchTestEvent {
  const WatchTestStarted();
}

final class WatchTestAppChanged extends WatchTestEvent {
  const WatchTestAppChanged(this.app);

  final TestAppKind app;

  @override
  List<Object?> get props => [app];
}

sealed class WatchTestSendEvent extends WatchTestEvent {
  const WatchTestSendEvent();
}

final class WatchTestNotificationRequested extends WatchTestSendEvent {
  const WatchTestNotificationRequested({
    required this.title,
    required this.body,
  });

  final String title;
  final String body;

  @override
  List<Object?> get props => [title, body];
}

final class WatchTestCallRequested extends WatchTestSendEvent {
  const WatchTestCallRequested({required this.name, required this.number});

  final String name;
  final String number;

  @override
  List<Object?> get props => [name, number];
}

final class WatchTestCallEndRequested extends WatchTestSendEvent {
  const WatchTestCallEndRequested();
}

final class WatchTestMissedCallRequested extends WatchTestSendEvent {
  const WatchTestMissedCallRequested({
    required this.name,
    required this.number,
  });

  final String name;
  final String number;

  @override
  List<Object?> get props => [name, number];
}

final class WatchTestRawFrameRequested extends WatchTestSendEvent {
  const WatchTestRawFrameRequested(this.hex);

  final String hex;

  @override
  List<Object?> get props => [hex];
}

final class _WatchTestRejected extends WatchTestSendEvent {
  const _WatchTestRejected();
}
