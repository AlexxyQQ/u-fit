/// A setting the E500 accepts. Each one is a fixed list of numbers.
enum WatchOption {
  /// [on]
  raiseToWake,

  /// [start minute of day, end minute of day]
  raiseToWakeHours,

  /// [start minute of day, end minute of day]; equal times mean off.
  doNotDisturb,

  /// [on]
  sedentary,

  /// [interval minutes, steps, start hour, end hour]
  sedentaryDetails,

  /// [on, start minute of day, cups, interval minutes, cups drunk today]
  drinkWater,

  /// [on, beats per minute]
  maxHeartRate,

  /// [interval in 5-minute units, 0 is off]. The watch only keeps 0, 1, 2, 4
  /// and 6, as the vendor app offers; it zeroes any other code.
  heartRateInterval,

  /// [on]
  stressMonitoring,

  /// [steps, calories, active minutes]
  dailyGoals,

  /// [steps, calories, active minutes]
  trainingDayGoals,

  /// [on, weekday bits starting Sunday]
  trainingDays,

  /// [0 Celsius, 1 Fahrenheit]
  temperatureUnit,

  /// [on]
  powerSaving,

  /// [reminder bits, cycle days, period days, month from 0, day, minute of day]
  cycleReminders,

  /// [height cm, weight kg, age, 0 male 1 female]. The watch cannot report it.
  profile;

  static const List<int> heartRateIntervals = [0, 1, 2, 4, 6];

  /// The kept interval closest to [code]; a tie takes the shorter one.
  static int nearestHeartRateInterval({required int code}) => heartRateIntervals
      .reduce((a, b) => (b - code).abs() < (a - code).abs() ? b : a);
}
