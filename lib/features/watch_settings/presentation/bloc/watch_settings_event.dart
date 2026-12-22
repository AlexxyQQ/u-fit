part of 'watch_settings_bloc.dart';

sealed class WatchSettingsEvent extends Equatable {
  const WatchSettingsEvent();
  @override
  List<Object?> get props => [];
}

final class WatchSettingsStarted extends WatchSettingsEvent {
  const WatchSettingsStarted();
}

/// Reads the settings from the watch without touching what is still unsent.
final class WatchSettingsRefresh extends WatchSettingsEvent {
  const WatchSettingsRefresh();
}

/// A change by the user. The state shows it at once; the watch gets it later.
sealed class WatchSettingsAction extends WatchSettingsEvent {
  const WatchSettingsAction();
}

final class WatchSettingsGoalChanged extends WatchSettingsAction {
  const WatchSettingsGoalChanged(this.steps);
  final int steps;
  @override
  List<Object?> get props => [steps];
}

final class WatchSettingsDisplayTimeChanged extends WatchSettingsAction {
  const WatchSettingsDisplayTimeChanged(this.seconds);
  final int seconds;
  @override
  List<Object?> get props => [seconds];
}

final class WatchSettingsTimeFormatChanged extends WatchSettingsAction {
  const WatchSettingsTimeFormatChanged(this.value);
  final int value;
  @override
  List<Object?> get props => [value];
}

final class WatchSettingsLanguageChanged extends WatchSettingsAction {
  const WatchSettingsLanguageChanged({required this.value});

  final int value;

  @override
  List<Object?> get props => [value];
}

final class WatchSettingsUnitsChanged extends WatchSettingsAction {
  const WatchSettingsUnitsChanged(this.value);
  final int value;
  @override
  List<Object?> get props => [value];
}

final class WatchSettingsRetried extends WatchSettingsEvent {
  const WatchSettingsRetried();
}
