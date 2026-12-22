part of 'watch_controls_bloc.dart';

final class WatchControlsState extends Equatable {
  const WatchControlsState({
    this.ready = false,
    this.busy = false,
    this.failed = false,
    this.options = const {},
    this.alarms,
    this.contacts = const [],
    this.pendingCount = 0,
    this.failedKeys = const {},
  });

  final bool ready;

  /// Always false: a change never locks the controls. Kept for older widgets.
  final bool busy;

  /// A read from the watch or a save on the phone did not work.
  final bool failed;
  final Map<WatchOption, List<int>> options;

  /// Null until the watch has answered.
  final List<WatchAlarm>? alarms;
  final List<WatchContact> contacts;

  /// Changes still on their way to the watch.
  final int pendingCount;

  final Set<String> failedKeys;

  bool get canAct => ready && !busy;

  bool get isSyncing => pendingCount > 0;

  bool get hasUnsent => failedKeys.isNotEmpty;

  WatchControlsState withOption({
    required WatchOption option,
    required List<int> values,
  }) => copyWith(options: {...options, option: values});

  WatchControlsState copyWith({
    bool? ready,
    bool? busy,
    bool? failed,
    Map<WatchOption, List<int>>? options,
    List<WatchAlarm>? alarms,
    List<WatchContact>? contacts,
    int? pendingCount,
    Set<String>? failedKeys,
  }) => WatchControlsState(
    ready: ready ?? this.ready,
    busy: busy ?? this.busy,
    failed: failed ?? this.failed,
    options: options ?? this.options,
    alarms: alarms ?? this.alarms,
    contacts: contacts ?? this.contacts,
    pendingCount: pendingCount ?? this.pendingCount,
    failedKeys: failedKeys ?? this.failedKeys,
  );

  @override
  List<Object?> get props => [
    ready,
    busy,
    failed,
    options,
    alarms,
    contacts,
    pendingCount,
    failedKeys,
  ];
}
