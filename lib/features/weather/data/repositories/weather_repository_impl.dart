import 'package:injectable/injectable.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/error/guard.dart';
import '../../../../core/error/typedef.dart';
import '../../../../core/services/watch_link/domain/entities/watch_protocol_event.dart';
import '../../../../core/services/watch_link/domain/entities/watch_weather.dart';
import '../../../../core/services/watch_link/domain/enums/watch_option.dart';
import '../../../../core/services/watch_link/domain/watch_protocol.dart';
import '../../../../core/services/watch_link/domain/watch_settings_protocol.dart';
import '../../../../core/services/watch_link/domain/watch_write_breaker.dart';
import '../../../../core/storage/key_value_stores.dart';
import '../../domain/enums/weather_interval.dart';
import '../../domain/enums/weather_source.dart';
import '../../domain/repositories/weather_repository.dart';
import '../data_sources/local/device_location_data_source.dart';
import '../data_sources/remote/open_meteo_data_source.dart';

@LazySingleton(as: IWeatherRepository)
class WeatherRepositoryImpl implements IWeatherRepository {
  const WeatherRepositoryImpl({
    required OpenMeteoDataSource remote,
    required DeviceLocationDataSource location,
    required IPreferencesStore preferences,
    required IWatchProtocol protocol,
    required IWatchSettingsProtocol settings,
    required IWatchWriteBreaker breaker,
    @ignoreParam DateTime Function() clock = DateTime.now,
  }) : _breaker = breaker,
       _clock = clock,
       _remote = remote,
       _location = location,
       _preferences = preferences,
       _protocol = protocol,
       _settings = settings;

  static const String _cityKey = 'weather.city';
  static const String _autoKey = 'weather.auto';
  static const String _intervalKey = 'weather.interval';
  static const String _sourceKey = 'weather.source';
  static const String _attemptKey = 'weather.attemptAt';
  static const String breakerKind = 'weather';

  final OpenMeteoDataSource _remote;
  final DeviceLocationDataSource _location;
  final IPreferencesStore _preferences;
  final IWatchProtocol _protocol;
  final IWatchSettingsProtocol _settings;
  final IWatchWriteBreaker _breaker;
  final DateTime Function() _clock;

  @override
  String? readCity() => _preferences.getString(key: _cityKey);

  @override
  ({WeatherSource source, bool auto, WeatherInterval interval}) readSchedule() {
    final saved = _preferences.getString(key: _intervalKey);
    final source = _preferences.getString(key: _sourceKey);
    return (
      source: WeatherSource.values.firstWhere(
        (value) => value.name == source,
        orElse: () =>
            readCity() == null ? WeatherSource.here : WeatherSource.city,
      ),
      auto: _preferences.getBool(key: _autoKey) ?? true,
      interval: WeatherInterval.values.firstWhere(
        (interval) => interval.name == saved,
        orElse: () => WeatherInterval.hour,
      ),
    );
  }

  @override
  ResultFuture<void> saveSchedule({
    required WeatherSource source,
    required bool auto,
    required WeatherInterval interval,
  }) => guard(() async {
    final before = readSchedule();
    if (source != before.source || (auto && !before.auto)) {
      await _preferences.remove(key: _attemptKey);
    }
    await _breaker.reset(kind: breakerKind);
    await _preferences.setString(key: _sourceKey, value: source.name);
    await _preferences.setBool(key: _autoKey, value: auto);
    await _preferences.setString(key: _intervalKey, value: interval.name);
  });

  @override
  Stream<void> get watchRequests =>
      _protocol.events.where((event) => event is WatchWeatherRequested);

  @override
  Stream<void> get moves => _location.moves();

  @override
  ResultFuture<WatchWeather> fetchHere() => guard(() async {
    final here = await _location.current();
    return _remote.fetchAt(
      latitude: here.latitude,
      longitude: here.longitude,
      name: null,
    );
  });

  @override
  ResultFuture<WatchWeather> fetch({required String city}) => guard(() async {
    final weather = await _remote.fetch(city: city);
    await _preferences.setString(key: _cityKey, value: city);
    return weather;
  });

  @override
  DateTime? readAttempt() {
    final saved = int.tryParse(_preferences.getString(key: _attemptKey) ?? '');
    return saved == null ? null : DateTime.fromMillisecondsSinceEpoch(saved);
  }

  @override
  Stream<bool> get automaticHeld => Stream.multi((controller) {
    void report() => controller.add(_breaker.isHeld(kind: breakerKind));
    report();
    final subscription = _breaker.changes.listen((_) => report());
    controller.onCancel = subscription.cancel;
  });

  @override
  ResultFuture<void> sendToWatch({
    required WatchWeather weather,
    required bool automatic,
  }) => guard(() async {
    if (!automatic) {
      await _breaker.reset(kind: breakerKind);
    }
    final fahrenheit = await _settings
        .readOption(option: WatchOption.temperatureUnit)
        .then((unit) => unit.first == 1)
        .onError<RequestTimeoutException>((_, _) => false);
    Future<void> write() async {
      await _preferences.setString(
        key: _attemptKey,
        value: '${_clock().millisecondsSinceEpoch}',
      );
      await _protocol.sendWeather(weather: weather, fahrenheit: fahrenheit);
    }

    if (!automatic) {
      await write();
    } else if (!await _breaker.run(kind: breakerKind, write: write)) {
      throw const ValidationException(debugMessage: 'Automatic send is held');
    }
  });
}
