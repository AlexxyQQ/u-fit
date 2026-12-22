import '../../../health/domain/entities/health_day.dart';

abstract final class HealthDayPayloadEncoder {
  static String dayKey({required DateTime date}) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  static List<Map<String, Object?>> encodeDays({
    required List<HealthDay> days,
  }) => [
    for (final day in days)
      if (!day.isEmpty) encodeDay(day: day),
  ];

  static Map<String, Object?> encodeDay({required HealthDay day}) {
    final startOfDay = DateTime(day.date.year, day.date.month, day.date.day);
    final sleepWindow = _sleepWindow(day: day, startOfDay: startOfDay);
    final heartSamples = _heartSamples(day: day, startOfDay: startOfDay);

    return {
      'dateEpochMs': startOfDay.millisecondsSinceEpoch,
      'steps': day.steps,
      'distanceMeters': day.distanceMeters,
      'calories': day.calories,
      'sleepStartEpochMs': sleepWindow?.start.millisecondsSinceEpoch,
      'sleepEndEpochMs': sleepWindow?.end.millisecondsSinceEpoch,
      'deepMinutes': day.deepMinutes,
      'lightMinutes': day.lightMinutes,
      'remMinutes': day.remMinutes,
      'awakeMinutes': day.awakeMinutes,
      'heartSamples': heartSamples,
    };
  }

  static ({DateTime start, DateTime end})? _sleepWindow({
    required HealthDay day,
    required DateTime startOfDay,
  }) {
    final totalMinutes = day.sleepMinutes;
    if (totalMinutes <= 0) {
      return null;
    }
    final startMinute = day.sleepStart;
    final endMinute = day.sleepEnd;
    if (startMinute != null && endMinute != null) {
      final startBase = startMinute > endMinute
          ? startOfDay.subtract(const Duration(days: 1))
          : startOfDay;
      final start = startBase.add(Duration(minutes: startMinute));
      final end = startOfDay.add(Duration(minutes: endMinute));
      if (end.isAfter(start)) {
        return (start: start, end: end);
      }
    }
    final fallbackEnd = startOfDay.add(const Duration(hours: 7));
    final fallbackStart = fallbackEnd.subtract(Duration(minutes: totalMinutes));
    return (start: fallbackStart, end: fallbackEnd);
  }

  static List<Map<String, int>> _heartSamples({
    required HealthDay day,
    required DateTime startOfDay,
  }) {
    if (day.heartReadings.isNotEmpty) {
      return [
        for (final reading in day.heartReadings)
          if (reading.value > 0)
            {
              'epochMs': reading.time.millisecondsSinceEpoch,
              'bpm': reading.value,
            },
      ];
    }
    final average = day.heartAverage;
    if (average != null && average > 0) {
      return [
        {
          'epochMs': startOfDay
              .add(const Duration(hours: 12))
              .millisecondsSinceEpoch,
          'bpm': average,
        },
      ];
    }
    return const [];
  }
}
