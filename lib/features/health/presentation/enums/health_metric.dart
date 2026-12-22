import '../reports/bp_report.dart';
import '../reports/calories_report.dart';
import '../reports/health_report.dart';
import '../reports/heart_report.dart';
import '../reports/sleep_report.dart';
import '../reports/spo2_report.dart';
import '../reports/steps_report.dart';
import '../reports/stress_report.dart';

enum HealthMetric {
  steps,
  heart,
  calories,
  sleep,
  spo2,
  bp,
  stress;

  static HealthMetric parse(String name) =>
      values.asNameMap()[name] ?? HealthMetric.steps;

  bool get estimate => this == spo2 || this == bp || this == stress;

  HealthReport get report => switch (this) {
    steps => const StepsReport(),
    heart => const HeartReport(),
    calories => const CaloriesReport(),
    sleep => const SleepReport(),
    spo2 => const Spo2Report(),
    bp => const BpReport(),
    stress => const StressReport(),
  };
}
