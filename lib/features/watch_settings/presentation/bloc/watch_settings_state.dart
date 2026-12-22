part of 'watch_settings_bloc.dart';

class WatchSettingsState extends Equatable {
  const WatchSettingsState({
    this.ready = false,
    this.busy = false,
    this.failed = false,
    this.goal,
    this.language,
    this.displayTime,
    this.timeFormat,
    this.units,
    this.pendingCount = 0,
    this.failedKeys = const {},
  });
  final bool ready;

  /// Always false: a change never locks the controls. Kept for older widgets.
  final bool busy;

  /// A read from the watch or a save on the phone did not work.
  final bool failed;
  final int? goal;
  final ({int current, Set<int> supported})? language;
  final int? displayTime;
  final int? timeFormat;
  final int? units;

  /// Changes still on their way to the watch.
  final int pendingCount;

  final Set<String> failedKeys;

  bool get isSyncing => pendingCount > 0;

  bool get hasUnsent => failedKeys.isNotEmpty;

  WatchSettingsState copyWith({
    bool? ready,
    bool? busy,
    bool? failed,
    int? goal,
    ({int current, Set<int> supported})? language,
    int? displayTime,
    int? timeFormat,
    int? units,
    int? pendingCount,
    Set<String>? failedKeys,
  }) => WatchSettingsState(
    ready: ready ?? this.ready,
    busy: busy ?? this.busy,
    failed: failed ?? this.failed,
    goal: goal ?? this.goal,
    language: language ?? this.language,
    displayTime: displayTime ?? this.displayTime,
    timeFormat: timeFormat ?? this.timeFormat,
    units: units ?? this.units,
    pendingCount: pendingCount ?? this.pendingCount,
    failedKeys: failedKeys ?? this.failedKeys,
  );
  @override
  List<Object?> get props => [
    ready,
    busy,
    failed,
    goal,
    language,
    displayTime,
    timeFormat,
    units,
    pendingCount,
    failedKeys,
  ];
}
