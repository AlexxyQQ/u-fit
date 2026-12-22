import 'entities/watch_alarm.dart';
import 'entities/watch_contact.dart';
import 'enums/watch_option.dart';

abstract interface class IWatchSettingsProtocol {
  Future<List<int>> readOption({required WatchOption option});

  /// Writes and, where the watch can report it, reads the value back.
  Future<List<int>> writeOption({
    required WatchOption option,
    required List<int> values,
  });
  Future<List<WatchAlarm>> readAlarms();
  Future<List<WatchAlarm>> saveAlarm({required WatchAlarm alarm});
  Future<List<WatchAlarm>> deleteAlarm({required int id});
  Future<void> saveContact({required WatchContact contact});
  Future<void> deleteContact({required int id});
  Future<void> findWatch();
  Future<int> readStepGoal();
  Future<({int current, Set<int> supported})> readLanguage();
  Future<({int current, Set<int> supported})> setLanguage({required int value});
  Future<int> readTimeFormat();
  Future<int> setTimeFormat({required int value});
  Future<int> readUnits();
  Future<int> setUnits({required int value});
  Future<int> readDisplayTime();
  Future<int> setDisplayTime({required int seconds});
  Future<int> setStepGoal({required int steps});
}
