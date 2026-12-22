import '../../../../core/error/typedef.dart';
import '../../../../core/services/watch_link/domain/entities/watch_alarm.dart';
import '../../../../core/services/watch_link/domain/entities/watch_contact.dart';
import '../../../../core/services/watch_link/domain/enums/watch_option.dart';
import '../entities/watch_sync_status.dart';

/// The `set`, `save` and `delete` methods keep the new value on the phone and
/// return at once; the watch gets it later from a queue, see [syncStatus].
abstract interface class IWatchSettingsRepository {
  /// What is still waiting to go to the watch.
  Stream<WatchSyncStatus> get syncStatus;

  ResultFuture<void> retryFailedWrites();

  ResultFuture<List<int>> readOption({required WatchOption option});
  ResultFuture<List<int>> setOption({
    required WatchOption option,
    required List<int> values,
  });
  ResultFuture<List<WatchAlarm>> readAlarms();
  ResultFuture<void> saveAlarm({required WatchAlarm alarm});
  ResultFuture<void> deleteAlarm({required int id});

  /// Contacts sent from this app; the watch cannot list them.
  ResultFuture<List<WatchContact>> readContacts();
  ResultFuture<List<WatchContact>> saveContact({required WatchContact contact});
  ResultFuture<List<WatchContact>> deleteContact({required int id});
  ResultFuture<void> findWatch();
  ResultFuture<int> readStepGoal();
  ResultFuture<({int current, Set<int> supported})> readLanguage();
  ResultFuture<void> setLanguage({required int value});
  ResultFuture<int> readTimeFormat();
  ResultFuture<int> setTimeFormat({required int value});
  ResultFuture<int> readUnits();
  ResultFuture<int> setUnits({required int value});
  ResultFuture<int> readDisplayTime();
  ResultFuture<int> setDisplayTime({required int seconds});
  ResultFuture<int> setStepGoal({required int steps});

  /// How many settings saved on the phone the watch no longer holds. Settings
  /// the phone has not saved yet take the watch's value.
  ResultFuture<int> checkSavedSettings();

  /// Sends the saved settings, alarms and contacts the watch lacks.
  ResultFuture<({int sent, int failed})> restoreSavedSettings();

  /// Saves what the watch holds now in place of the older copy.
  ResultFuture<void> keepWatchSettings();
}
