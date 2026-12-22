enum WeatherInterval {
  fiveMinutes(Duration(minutes: 5)),
  tenMinutes(Duration(minutes: 10)),
  thirtyMinutes(Duration(minutes: 30)),
  hour(Duration(hours: 1)),
  twoHours(Duration(hours: 2)),
  threeHours(Duration(hours: 3)),
  sixHours(Duration(hours: 6)),
  move(null);

  const WeatherInterval(this.period);

  final Duration? period;

  bool get frequent {
    final period = this.period;
    return period != null && period < const Duration(minutes: 30);
  }
}
