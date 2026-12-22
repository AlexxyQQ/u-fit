import 'entities/health_records.dart';
import 'enums/spot_kind.dart';

/// Records stored on the watch. [daysAgo] is 0 for today. Null means the watch
/// did not answer.
abstract interface class IWatchHealthProtocol {
  Future<ActivityTotals?> readActivity({required int daysAgo});

  Future<List<SleepSegment>?> readSleep({required int daysAgo});

  /// One sample every five minutes from midnight; 0 means no reading.
  Future<List<int>?> readHeartRate({required int daysAgo});

  /// Stress scores, one every 30 minutes from midnight (0 and 1 days ago only);
  /// 0 means no reading.
  Future<List<int>?> readStress({required int daysAgo});

  /// Readings taken on the watch or from the phone, newest last.
  Future<List<SpotReading>?> readSpot({required SpotKind kind});
}
