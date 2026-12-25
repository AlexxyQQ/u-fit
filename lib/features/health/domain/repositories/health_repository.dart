import '../../../../core/error/typedef.dart';
import '../entities/health_day.dart';
import '../enums/health_section.dart';

abstract interface class IHealthRepository {
  /// Days saved on the phone, newest first.
  List<HealthDay> readSaved();

  Stream<List<HealthDay>> get changes;

  /// Reads the last week from the watch and merges it into the saved days.
  ResultFuture<List<HealthDay>> sync();

  ResultFuture<List<HealthDay>> editSection({
    required HealthDay day,
    required HealthSection section,
  });

  ResultFuture<List<HealthDay>> deleteSection({
    required DateTime date,
    required HealthSection section,
  });

  ResultFuture<List<HealthDay>> deleteDay({required DateTime date});
}
