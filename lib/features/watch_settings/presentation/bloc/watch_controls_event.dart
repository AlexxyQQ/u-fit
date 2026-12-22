part of 'watch_controls_bloc.dart';

sealed class WatchControlsEvent extends Equatable {
  const WatchControlsEvent();

  @override
  List<Object?> get props => [];
}

final class WatchControlsStarted extends WatchControlsEvent {
  const WatchControlsStarted();
}

/// Reads every setting from the watch without touching what is still unsent.
final class WatchControlsRefreshed extends WatchControlsEvent {
  const WatchControlsRefreshed();
}

/// A change by the user. The state shows it at once; the watch gets it later.
sealed class WatchControlsAction extends WatchControlsEvent {
  const WatchControlsAction();
}

final class WatchControlsOptionChanged extends WatchControlsAction {
  const WatchControlsOptionChanged({
    required this.option,
    required this.values,
  });

  final WatchOption option;
  final List<int> values;

  @override
  List<Object?> get props => [option, values];
}

final class WatchControlsAlarmSaved extends WatchControlsAction {
  const WatchControlsAlarmSaved(this.alarm);

  final WatchAlarm alarm;

  @override
  List<Object?> get props => [alarm];
}

final class WatchControlsAlarmDeleted extends WatchControlsAction {
  const WatchControlsAlarmDeleted(this.id);

  final int id;

  @override
  List<Object?> get props => [id];
}

final class WatchControlsContactSaved extends WatchControlsAction {
  const WatchControlsContactSaved(this.contact);

  final WatchContact contact;

  @override
  List<Object?> get props => [contact];
}

final class WatchControlsContactDeleted extends WatchControlsAction {
  const WatchControlsContactDeleted(this.id);

  final int id;

  @override
  List<Object?> get props => [id];
}

final class WatchControlsFindRequested extends WatchControlsEvent {
  const WatchControlsFindRequested();
}

final class WatchControlsRetried extends WatchControlsEvent {
  const WatchControlsRetried();
}
