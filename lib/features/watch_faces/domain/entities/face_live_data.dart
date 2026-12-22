/// What the watch would show right now; the designer preview feeds it to the
/// painter so a face reads like it will on the wrist.
class FaceLiveData {
  const FaceLiveData({
    required this.now,
    this.steps = 0,
    this.stepGoal = 10000,
    this.heartRate = 0,
    this.calories = 0,
    this.calorieGoal = 300,
    this.distanceKm = 0,
    this.battery = 100,
    this.sleepMinutes = 0,
    this.temperatureC,
    this.weather = '',
  });

  /// Fixed sample for tests and for a preview before the watch has been read.
  static final FaceLiveData sample = FaceLiveData(
    now: DateTime(2026, 1, 1, 10, 9, 30),
    steps: 6420,
    heartRate: 72,
    calories: 180,
    distanceKm: 4.3,
    battery: 80,
    sleepMinutes: 432,
    temperatureC: 20,
    weather: 'SUNNY',
  );

  final DateTime now;
  final int steps;
  final int stepGoal;

  /// Beats per minute; 0 means no reading yet.
  final int heartRate;
  final int calories;
  final int calorieGoal;
  final double distanceKm;

  /// Percent, 0 to 100.
  final int battery;
  final int sleepMinutes;

  /// Null until a forecast has been read.
  final int? temperatureC;
  final String weather;

  FaceLiveData copyWith({DateTime? now}) => FaceLiveData(
    now: now ?? this.now,
    steps: steps,
    stepGoal: stepGoal,
    heartRate: heartRate,
    calories: calories,
    calorieGoal: calorieGoal,
    distanceKm: distanceKm,
    battery: battery,
    sleepMinutes: sleepMinutes,
    temperatureC: temperatureC,
    weather: weather,
  );
}
