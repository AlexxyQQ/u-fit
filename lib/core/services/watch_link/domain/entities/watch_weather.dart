import 'package:equatable/equatable.dart';

import '../enums/watch_condition.dart';

class WatchForecastDay extends Equatable {
  const WatchForecastDay({
    required this.condition,
    required this.low,
    required this.high,
  });

  final WatchCondition condition;

  /// Degrees Celsius.
  final double low;
  final double high;

  @override
  List<Object?> get props => [condition, low, high];
}

class WatchWeather extends Equatable {
  const WatchWeather({
    required this.city,
    required this.condition,
    required this.temperature,
    required this.sunrise,
    required this.sunset,
    required this.days,
  });

  final String city;
  final WatchCondition condition;

  /// Degrees Celsius.
  final double temperature;

  /// Minutes after midnight.
  final int sunrise;
  final int sunset;

  /// Starts with today.
  final List<WatchForecastDay> days;

  @override
  List<Object?> get props => [
    city,
    condition,
    temperature,
    sunrise,
    sunset,
    days,
  ];
}
