part of 'health_report_cubit.dart';

final class HealthReportState extends Equatable {
  const HealthReportState({
    required this.metric,
    required this.today,
    this.days = const [],
    this.stepGoal,
    this.calorieGoal,
    this.age,
    this.sort = ReportSort.newest,
    this.syncing = false,
    this.notice,
  });

  static const int window = 7;
  static const int oldest = 150;

  final HealthMetric metric;
  final DateTime today;
  final List<HealthDay> days;
  final int? stepGoal;
  final int? calorieGoal;
  final int? age;
  final ReportSort sort;
  final bool syncing;
  final HealthNotice? notice;

  static DateTime midnight(DateTime time) =>
      DateTime(time.year, time.month, time.day);

  HealthReport get report => metric.report;

  List<ReportDay> get week => [
    for (var ago = 0; ago < window; ago++)
      ReportDay(
        date: DateTime(today.year, today.month, today.day - ago),
        ago: ago,
        day: days
            .where(
              (day) =>
                  midnight(day.date) ==
                  DateTime(today.year, today.month, today.day - ago),
            )
            .firstOrNull,
      ),
  ];

  int? valueOf(ReportDay day) {
    final read = day.day;
    return read == null ? null : report.value(day: read);
  }

  List<SpotReading> get todayReadings {
    final day = week.first.day;
    return day == null ? const [] : report.readings(day: day);
  }

  List<int> get values => [...week.map(valueOf).nonNulls];

  int? get goal => report.goal(state: this);

  (int, int)? get band => report.band(state: this);

  int? get maxHeartRate {
    final age = this.age;
    return age == null || age >= oldest ? null : 220 - age;
  }

  List<ReportDay> get records {
    final days = week;
    int byValue(ReportDay a, ReportDay b, {required bool descending}) {
      final left = valueOf(a);
      final right = valueOf(b);
      if (left == null || right == null) {
        return left == right
            ? a.ago.compareTo(b.ago)
            : left == null
            ? 1
            : -1;
      }
      final order = descending ? right.compareTo(left) : left.compareTo(right);
      return order == 0 ? a.ago.compareTo(b.ago) : order;
    }

    return switch (sort) {
      ReportSort.newest => days,
      ReportSort.oldest => days.reversed.toList(),
      ReportSort.highest =>
        days..sort((a, b) => byValue(a, b, descending: true)),
      ReportSort.lowest =>
        days..sort((a, b) => byValue(a, b, descending: false)),
    };
  }

  HealthReportState copyWith({
    DateTime? today,
    List<HealthDay>? days,
    int? stepGoal,
    int? calorieGoal,
    int? age,
    ReportSort? sort,
    bool? syncing,
    ValueGetter<HealthNotice?>? notice,
  }) => HealthReportState(
    metric: metric,
    today: today ?? this.today,
    days: days ?? this.days,
    stepGoal: stepGoal ?? this.stepGoal,
    calorieGoal: calorieGoal ?? this.calorieGoal,
    age: age ?? this.age,
    sort: sort ?? this.sort,
    syncing: syncing ?? this.syncing,
    notice: notice == null ? this.notice : notice(),
  );

  @override
  List<Object?> get props => [
    metric,
    today,
    days,
    stepGoal,
    calorieGoal,
    age,
    sort,
    syncing,
    notice,
  ];
}
