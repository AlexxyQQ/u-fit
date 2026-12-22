import '../../../../core/error/typedef.dart';
import '../entities/health_day.dart';

abstract interface class IHealthRepository {
  /// Days saved on the phone, newest first.
  List<HealthDay> readSaved();

  /// Emits the saved days after each sync that brought in new readings.
  Stream<List<HealthDay>> get changes;

  /// Reads the last week from the watch and merges it into the saved days.
  ResultFuture<List<HealthDay>> sync();
}
