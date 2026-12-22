import 'package:easy_localization/easy_localization.dart';

import '../../../../config/constants/gen/locale_keys.g.dart';
import '../../domain/enums/weather_interval.dart';

extension WeatherIntervalText on WeatherInterval {
  String get tick => switch (this) {
    WeatherInterval.fiveMinutes => LocaleKeys.features_weather_every_fiveTick,
    WeatherInterval.tenMinutes => LocaleKeys.features_weather_every_tenTick,
    WeatherInterval.thirtyMinutes =>
      LocaleKeys.features_weather_every_thirtyTick,
    WeatherInterval.hour => LocaleKeys.features_weather_every_hourTick,
    WeatherInterval.twoHours => LocaleKeys.features_weather_every_twoHoursTick,
    WeatherInterval.threeHours =>
      LocaleKeys.features_weather_every_threeHoursTick,
    WeatherInterval.sixHours => LocaleKeys.features_weather_every_sixHoursTick,
    WeatherInterval.move => LocaleKeys.features_weather_every_moveTick,
  }.tr();

  String get label => switch (this) {
    WeatherInterval.fiveMinutes => LocaleKeys.features_weather_every_five,
    WeatherInterval.tenMinutes => LocaleKeys.features_weather_every_ten,
    WeatherInterval.thirtyMinutes => LocaleKeys.features_weather_every_thirty,
    WeatherInterval.hour => LocaleKeys.features_weather_every_hour,
    WeatherInterval.twoHours => LocaleKeys.features_weather_every_twoHours,
    WeatherInterval.threeHours => LocaleKeys.features_weather_every_threeHours,
    WeatherInterval.sixHours => LocaleKeys.features_weather_every_sixHours,
    WeatherInterval.move => LocaleKeys.features_weather_every_move,
  }.tr();
}
