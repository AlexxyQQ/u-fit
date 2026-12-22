part of 'about_you_cubit.dart';

final class AboutYouState extends Equatable {
  const AboutYouState({
    required this.today,
    this.days = const [],
    this.profile,
    this.stepGoal,
    this.failure,
  });

  static const int window = 7;

  final DateTime today;
  final List<HealthDay> days;
  final List<int>? profile;
  final int? stepGoal;
  final Failure? failure;

  int get heightCm => profile![0];

  int get weightKg => profile![1];

  int get age => profile![2];

  int get sex => profile![3];

  bool get female => sex == 1;

  bool get adult => age >= 18;

  List<HealthDay> get week {
    final end = DateTime(today.year, today.month, today.day + 1);
    final start = DateTime(today.year, today.month, today.day - window + 1);
    return [
      for (final day in days)
        if (!day.date.isBefore(start) && day.date.isBefore(end)) day,
    ];
  }

  int? averageOf(Iterable<int?> readings) {
    final values = readings.nonNulls.toList();
    return values.isEmpty
        ? null
        : (values.reduce((a, b) => a + b) / values.length).round();
  }

  int? get averageSteps => averageOf(week.map((day) => day.steps));

  int? get averageSleep => averageOf(
    week.map((day) => day.deepMinutes == null ? null : day.sleepMinutes),
  );

  int? get restingHeartRate => averageOf(week.map((day) => day.heartLow));

  int get restingKcal =>
      (10 * weightKg + 6.25 * heightCm - 5 * age + (female ? -161 : 5)).round();

  int get restingKcalShown => (restingKcal / 10).round() * 10;

  int? get dailyKcal {
    final steps = averageSteps;
    if (steps == null) {
      return null;
    }
    final factor = switch (steps) {
      < 5000 => 1.2,
      < 7500 => 1.375,
      < 10000 => 1.55,
      _ => 1.725,
    };
    return (restingKcal * factor / 10).round() * 10;
  }

  int get maxHeartRate => 220 - age;

  double get stepLengthCm => heightCm * (female ? 0.413 : 0.415);

  double? get goalKm {
    final goal = stepGoal;
    return goal == null ? null : goal * stepLengthCm / 100000;
  }

  List<AboutRow> get rows {
    final steps = averageSteps;
    final goal = stepGoal;
    final sleep = averageSleep;
    final heart = restingHeartRate;
    return [
      if (steps != null && goal != null)
        AboutRow(metric: AboutMetric.steps, average: steps, low: goal),
      if (sleep != null)
        AboutRow(
          metric: AboutMetric.sleep,
          average: sleep,
          low: SleepReport.needHours(age: age) * 60,
        ),
      if (heart != null && adult)
        AboutRow(metric: AboutMetric.heart, average: heart, low: 60, high: 100),
    ];
  }

  AboutYouState copyWith({
    List<HealthDay>? days,
    List<int>? profile,
    int? stepGoal,
    ValueGetter<Failure?>? failure,
  }) => AboutYouState(
    today: today,
    days: days ?? this.days,
    profile: profile ?? this.profile,
    stepGoal: stepGoal ?? this.stepGoal,
    failure: failure == null ? this.failure : failure(),
  );

  @override
  List<Object?> get props => [today, days, profile, stepGoal, failure];
}
