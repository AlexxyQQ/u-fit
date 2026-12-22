import 'package:equatable/equatable.dart';

import '../../../../core/services/watch_link/domain/enums/watch_option.dart';

/// Names a setting for the write-behind queue and the saved copy on the phone.
abstract final class WatchSettingKey {
  static const String stepGoal = 'stepGoal';
  static const String units = 'units';
  static const String timeFormat = 'timeFormat';
  static const String displayTime = 'displayTime';
  static const String language = 'language';
  static const String _alarmPrefix = 'alarm.';

  static String option(WatchOption option) => 'o.${option.name}';
  static String alarm(int id) => '$_alarmPrefix$id';
  static String contact(int id) => 'contact.$id';

  static bool isAlarm(String key) => key.startsWith(_alarmPrefix);

  static int alarmId(String key) =>
      int.parse(key.substring(_alarmPrefix.length));

  /// Settings shown by the watch settings bloc; the rest belong to the controls.
  static bool isGeneral(String key) =>
      key == stepGoal ||
      key == units ||
      key == timeFormat ||
      key == displayTime ||
      key == language;
}

/// What the phone still has to send to the watch.
class WatchSyncStatus extends Equatable {
  const WatchSyncStatus({this.pending = const {}, this.failed = const {}});

  /// Waiting to be sent, including while the watch is away.
  final Set<String> pending;

  final Set<String> failed;

  Set<String> get queued => {...pending, ...failed};

  bool isQueued({required String key}) =>
      pending.contains(key) || failed.contains(key);

  WatchSyncStatus only({required bool Function(String key) test}) =>
      WatchSyncStatus(
        pending: pending.where(test).toSet(),
        failed: failed.where(test).toSet(),
      );

  @override
  List<Object?> get props => [pending, failed];
}
