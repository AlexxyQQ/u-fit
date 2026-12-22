part of 'weather_bloc.dart';

sealed class WeatherEvent extends Equatable {
  const WeatherEvent();

  @override
  List<Object?> get props => [];
}

final class WeatherStarted extends WeatherEvent {
  const WeatherStarted();
}

final class WeatherSyncRequested extends WeatherEvent {
  const WeatherSyncRequested({this.city, this.trigger = WeatherTrigger.user});

  final String? city;
  final WeatherTrigger trigger;

  @override
  List<Object?> get props => [city, trigger];
}

final class WeatherScheduleChanged extends WeatherEvent {
  const WeatherScheduleChanged({this.source, this.auto, this.interval});

  final WeatherSource? source;
  final bool? auto;
  final WeatherInterval? interval;

  @override
  List<Object?> get props => [source, auto, interval];
}

final class WeatherHoldChanged extends WeatherEvent {
  const WeatherHoldChanged({required this.held});

  final bool held;

  @override
  List<Object?> get props => [held];
}
