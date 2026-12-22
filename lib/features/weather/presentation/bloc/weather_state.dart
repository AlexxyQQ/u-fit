part of 'weather_bloc.dart';

final class WeatherState extends Equatable {
  const WeatherState({
    this.city = '',
    this.source = WeatherSource.here,
    this.weather,
    this.sentAt,
    this.sentFrom,
    this.busy = false,
    this.sent,
    this.failure,
    this.auto = true,
    this.interval = WeatherInterval.hour,
    this.held = false,
  });

  final String city;
  final WeatherSource source;
  final WatchWeather? weather;
  final DateTime? sentAt;
  final WeatherSource? sentFrom;
  final bool busy;
  final bool? sent;
  final Failure? failure;
  final bool auto;
  final WeatherInterval interval;
  final bool held;

  bool get isPausedForSafety => auto && held;

  List<WeatherInterval> get stops => source == WeatherSource.here
      ? WeatherInterval.values
      : [
          for (final stop in WeatherInterval.values)
            if (stop != WeatherInterval.move) stop,
        ];

  DateTime? get nextAt {
    final period = interval.period;
    return auto && period != null ? sentAt?.add(period) : null;
  }

  String nameText({required bool locationOff}) =>
      sentAt != null && weather != null
      ? weather!.city
      : (locationOff
                ? LocaleKeys.features_weather_locationOff
                : LocaleKeys.features_weather_nothingSent)
            .tr();

  String lineText({required bool locationOff}) {
    final shown = sentAt == null ? null : weather;
    if (shown == null) {
      return (locationOff
              ? LocaleKeys.features_weather_locationOffDetail
              : LocaleKeys.features_weather_nothingSentDetail)
          .tr();
    }
    final today = shown.days.firstOrNull;
    return LocaleKeys.features_weather_summary.tr(
      namedArgs: {
        'now': '${shown.temperature.round()}',
        'low': '${today?.low.round() ?? '–'}',
        'high': '${today?.high.round() ?? '–'}',
      },
    );
  }

  String whenText({required bool ready}) {
    final at = sentAt;
    if (at == null) {
      return '';
    }
    final clock = DateFormat.Hm();
    final stamp = LocaleKeys.features_weather_sentAt.tr(
      namedArgs: {'time': clock.format(at)},
    );
    final sent = sentFrom == WeatherSource.here
        ? LocaleKeys.features_weather_yourLocation.tr(
            namedArgs: {'sent': stamp},
          )
        : stamp;
    final next = nextAt;
    final moving = auto && interval == WeatherInterval.move;
    if (isPausedForSafety || (next == null && !moving)) {
      return sent;
    }
    if (!ready) {
      return LocaleKeys.features_weather_paused.tr(namedArgs: {'sent': sent});
    }
    return next == null
        ? LocaleKeys.features_weather_nextMove.tr(namedArgs: {'sent': sent})
        : LocaleKeys.features_weather_next.tr(
            namedArgs: {'sent': sent, 'time': clock.format(next)},
          );
  }

  String get shortPrivacyText =>
      (source == WeatherSource.here
              ? LocaleKeys.features_weather_privacyShortHere
              : LocaleKeys.features_weather_privacyShort)
          .tr();

  List<String> timeline({required DateTime now}) {
    final period = interval.period;
    if (period == null) {
      return const [];
    }
    final from = sentAt ?? now;
    return [
      (sentAt == null
              ? LocaleKeys.features_weather_nowLabel
              : LocaleKeys.features_weather_sentLabel)
          .tr(),
      for (var step = 1; step < 4; step++)
        DateFormat.Hm().format(from.add(period * step)),
    ];
  }

  String get everyText =>
      auto ? interval.label : LocaleKeys.features_weather_off.tr();

  String get noteText =>
      (!auto
              ? LocaleKeys.features_weather_noteOff
              : interval == WeatherInterval.move
              ? LocaleKeys.features_weather_noteMove
              : interval.frequent
              ? LocaleKeys.features_weather_noteBattery
              : LocaleKeys.features_weather_noteSchedule)
          .tr();

  String get privacyText =>
      (source == WeatherSource.here
              ? LocaleKeys.features_weather_privacyHere
              : LocaleKeys.features_weather_privacy)
          .tr();

  WeatherState copyWith({
    String? city,
    WeatherSource? source,
    WatchWeather? weather,
    DateTime? sentAt,
    WeatherSource? sentFrom,
    bool? busy,
    bool? Function()? sent,
    Failure? Function()? failure,
    bool? auto,
    WeatherInterval? interval,
    bool? held,
  }) => WeatherState(
    city: city ?? this.city,
    source: source ?? this.source,
    weather: weather ?? this.weather,
    sentAt: sentAt ?? this.sentAt,
    sentFrom: sentFrom ?? this.sentFrom,
    busy: busy ?? this.busy,
    sent: sent == null ? this.sent : sent(),
    failure: failure == null ? this.failure : failure(),
    auto: auto ?? this.auto,
    interval: interval ?? this.interval,
    held: held ?? this.held,
  );

  @override
  List<Object?> get props => [
    city,
    source,
    weather,
    sentAt,
    sentFrom,
    busy,
    sent,
    failure,
    auto,
    interval,
    held,
  ];
}
