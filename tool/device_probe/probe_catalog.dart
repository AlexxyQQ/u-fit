import 'dart:async';
import 'dart:convert';

import 'package:get_it/get_it.dart';
import 'package:ultima_companion/core/services/watch_link/data/moyoung/moyoung_session.dart';
import 'package:ultima_companion/core/services/watch_link/data/moyoung/moyoung_weather.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/discovered_watch.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/watch_weather.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/watch_condition.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/watch_option.dart';
import 'package:ultima_companion/core/services/watch_link/domain/watch_face_protocol.dart';
import 'package:ultima_companion/core/services/watch_link/domain/watch_protocol.dart';
import 'package:ultima_companion/core/services/watch_link/domain/watch_settings_protocol.dart';
import 'package:ultima_companion/core/services/watch_link/domain/watch_transport.dart';
import 'package:ultima_companion/core/storage/key_value_stores.dart';
import 'package:ultima_companion/features/health/domain/repositories/health_repository.dart';
import 'package:ultima_companion/features/watch_connection/data/data_sources/local/watch_local_data_source.dart';
import 'package:ultima_companion/features/weather/domain/enums/weather_source.dart';
import 'package:ultima_companion/features/weather/domain/repositories/weather_repository.dart';

import 'probe_monitor.dart';
import 'probe_setting.dart';
import 'probe_settings.dart';
import 'probe_step.dart';

class ProbeCatalog {
  ProbeCatalog({required GetIt locator, required ProbeMonitor monitor})
    : _locator = locator,
      _monitor = monitor;

  static const Duration _readyLimit = Duration(seconds: 90);
  static const Duration _scanTime = Duration(seconds: 10);
  static const String _originalPrefix = 'probe.original.';
  static const String _slotKey = '${_originalPrefix}slot';
  static const List<int> _builtInSlots = [1, 2, 3, 4, 6];

  final GetIt _locator;
  final ProbeMonitor _monitor;

  IWatchTransport get _transport => _locator<IWatchTransport>();
  MoYoungSession get _session => _locator<MoYoungSession>();
  IWatchFaceProtocol get _faces => _locator<IWatchFaceProtocol>();
  IWatchSettingsProtocol get _settings => _locator<IWatchSettingsProtocol>();
  IPreferencesStore get _preferences => _locator<IPreferencesStore>();

  late final List<ProbeSetting> _all = ProbeSettings(
    protocol: _settings,
    preferences: _preferences,
    session: _session,
  ).all;

  late final List<ProbeStep> steps = [
    ProbeStep(name: 'connect', action: _connect, needsReady: false),
    ProbeStep(
      name: 'disconnect',
      action: _disconnect,
      needsReady: false,
      observes: false,
    ),
    ProbeStep(name: 'handshake_again', action: _handshakeAgain),
    ProbeStep(
      name: 'idle',
      action: ({required markWrite}) async {
        markWrite();
        return null;
      },
    ),
    ProbeStep(name: 'snapshot', action: _snapshot),
    ProbeStep(name: 'read_faces', action: _readFaces),
    ProbeStep(name: 'health_sync', action: _healthSync),
    ProbeStep(name: 'read_burst', action: _readBurst),
    for (final slot in _builtInSlots) ...[
      ProbeStep(
        name: 'slot_$slot',
        action: ({required markWrite}) =>
            _selectSlot(slot: slot, readBack: false, markWrite: markWrite),
      ),
      ProbeStep(
        name: 'slot_${slot}_app',
        action: ({required markWrite}) =>
            _selectSlot(slot: slot, readBack: true, markWrite: markWrite),
      ),
    ],
    ProbeStep(name: 'slot_restore', action: _restoreSlot),
    for (final (index, name) in const ['43', 'b5', '42'].indexed)
      ProbeStep(
        name: 'weather_$name',
        action: ({required markWrite}) =>
            _weatherFrame(index: index, markWrite: markWrite),
      ),
    ProbeStep(name: 'weather_together', action: _weatherTogether),
    ProbeStep(name: 'weather_real', action: _weatherReal),
    for (final setting in _all)
      for (final mode in const ['same', 'change', 'restore'])
        ProbeStep(
          name: 'set_${setting.name}_$mode',
          action: ({required markWrite}) =>
              _set(setting: setting, mode: mode, markWrite: markWrite),
        ),
    ProbeStep(
      name: 'find_watch',
      action: ({required markWrite}) async {
        markWrite();
        await _settings.findWatch();
        return null;
      },
    ),
  ];

  Future<Object?> _connect({required void Function() markWrite}) async {
    markWrite();
    if (_monitor.isReady) {
      return 'already ready';
    }
    _monitor.expectingDisconnect = false;
    final remembered = _locator<IWatchLocalDataSource>().read();
    if (remembered != null) {
      _monitor.say(text: 'connecting to remembered ${remembered.name}');
      try {
        await _transport.connect(deviceId: remembered.id);
        await _waitReady();
        return remembered.name;
      } on Exception catch (e) {
        _monitor.say(text: 'remembered watch failed: $e');
      }
    }
    var found = const <DiscoveredWatch>[];
    final scan = await _transport.startScan(timeout: _scanTime);
    await for (final watches in scan) {
      found = watches;
      if (watches.any((watch) => watch.isCompatible)) {
        break;
      }
    }
    await _transport.stopScan();
    final watch = found.where((w) => w.isCompatible).firstOrNull;
    if (watch == null) {
      throw StateError('No compatible watch found');
    }
    _monitor.say(text: 'connecting to ${watch.name}');
    await _transport.connect(deviceId: watch.id);
    await _waitReady();
    return watch.name;
  }

  Future<void> _waitReady() async {
    final end = DateTime.now().add(_readyLimit);
    while (!_monitor.isReady) {
      if (_monitor.isAborted || DateTime.now().isAfter(end)) {
        throw StateError('Watch did not become ready');
      }
      await Future<void>.delayed(const Duration(milliseconds: 200));
    }
  }

  Future<Object?> _disconnect({required void Function() markWrite}) async {
    markWrite();
    _monitor.expectingDisconnect = true;
    await _transport.disconnect();
    return null;
  }

  Future<Object?> _handshakeAgain({required void Function() markWrite}) async {
    await _disconnect(markWrite: () {});
    await Future<void>.delayed(const Duration(seconds: 3));
    return _connect(markWrite: markWrite);
  }

  Future<Object?> _snapshot({required void Function() markWrite}) async {
    markWrite();
    final values = <String, Object?>{
      'firmware': _session.state.firmware,
      'protocol': _session.state.protocolVersion,
      'battery': _session.state.battery,
      'mtu': _session.state.mtu,
    };
    final reads = <String, Future<Object?> Function()>{
      for (final setting in _all) setting.name: setting.read,
      'alarms': () async => [
        for (final a in await _settings.readAlarms())
          [a.id, a.hour, a.minute, a.enabled, a.days],
      ],
      'slot': _faces.currentSlot,
      'storage': _storage,
      'photoLayout': () async {
        final layout = await _faces.photoLayout();
        return [layout.timePosition, layout.topContent, layout.bottomContent];
      },
    };
    final drops = _monitor.drops.length;
    for (final MapEntry(key: name, value: read) in reads.entries) {
      if (_monitor.drops.length != drops) {
        break;
      }
      final value = await _attempt(read: read);
      values[name] = name == 'contact' && value is List ? 'stored' : value;
      _monitor.say(text: 'snapshot $name=${values[name]}');
    }
    return values;
  }

  Future<Object?> _storage() async {
    final storage = await _faces.storage();
    return {
      'activeFaceId': storage.activeFaceId,
      'maxBytes': storage.maxBytes,
      'templates': storage.templateIds,
    };
  }

  Future<Object?> _attempt({required Future<Object?> Function() read}) async {
    try {
      return await read();
    } on Exception catch (e) {
      return 'unavailable: $e';
    }
  }

  Future<Object?> _readFaces({required void Function() markWrite}) async {
    markWrite();
    return {
      'slot': await _attempt(read: _faces.currentSlot),
      'storage': await _attempt(read: _storage),
      'photoLayout': await _attempt(
        read: () async => (await _faces.photoLayout()).timePosition,
      ),
    };
  }

  Future<Object?> _healthSync({required void Function() markWrite}) async {
    markWrite();
    final result = await _locator<IHealthRepository>().sync();
    return result.fold(
      (failure) => failure.messageKey,
      (days) => '${days.length} days',
    );
  }

  Future<Object?> _readBurst({required void Function() markWrite}) async {
    markWrite();
    Future<void> options() async {
      final drops = _monitor.drops.length;
      for (final option in WatchOption.values) {
        if (option != WatchOption.profile && _monitor.drops.length == drops) {
          await _attempt(read: () => _settings.readOption(option: option));
        }
      }
    }

    await Future.wait<void>([
      _healthSync(markWrite: () {}),
      for (var i = 0; i < 5; i++) options(),
      _attempt(read: _settings.readAlarms),
      _attempt(read: _settings.readStepGoal),
      _attempt(read: _faces.currentSlot),
      _attempt(read: _storage),
    ]);
    return null;
  }

  Future<Object?> _selectSlot({
    required int slot,
    required bool readBack,
    required void Function() markWrite,
  }) async {
    final before = await _faces.currentSlot();
    if (_preferences.getString(key: _slotKey) == null) {
      await _preferences.setString(key: _slotKey, value: '$before');
    }
    final drops = _monitor.drops.length;
    markWrite();
    await _faces.selectSlot(slot: slot);
    if (!readBack || _monitor.drops.length != drops) {
      return {'before': before};
    }
    return {
      'before': before,
      'after': await _attempt(read: _faces.currentSlot),
      'storage': await _attempt(read: _storage),
    };
  }

  Future<Object?> _restoreSlot({required void Function() markWrite}) async {
    final stored = _preferences.getString(key: _slotKey);
    if (stored == null) {
      throw StateError('No original slot saved');
    }
    markWrite();
    await _faces.selectSlot(slot: int.parse(stored));
    await _preferences.remove(key: _slotKey);
    return {'restored': int.parse(stored)};
  }

  WatchWeather get _sample => const WatchWeather(
    city: 'Kathmandu',
    condition: WatchCondition.sunny,
    temperature: 20,
    sunrise: 402,
    sunset: 1029,
    days: [
      WatchForecastDay(condition: WatchCondition.sunny, low: 9, high: 22),
      WatchForecastDay(condition: WatchCondition.rainy, low: 8, high: 18),
      WatchForecastDay(condition: WatchCondition.haze, low: 8, high: 19),
      WatchForecastDay(condition: WatchCondition.sunny, low: 8, high: 21),
      WatchForecastDay(condition: WatchCondition.overcast, low: 9, high: 17),
      WatchForecastDay(condition: WatchCondition.sunny, low: 9, high: 22),
      WatchForecastDay(condition: WatchCondition.foggy, low: 8, high: 16),
    ],
  );

  Future<Object?> _weatherFrame({
    required int index,
    required void Function() markWrite,
  }) async {
    final write = MoYoungWeather.encode(
      weather: _sample,
      fahrenheit: await _fahrenheit(),
    )[index];
    markWrite();
    await _session.send(command: write.command, payload: write.payload);
    return null;
  }

  Future<bool> _fahrenheit() async =>
      (await _settings.readOption(option: WatchOption.temperatureUnit)).first ==
      1;

  Future<Object?> _weatherTogether({required void Function() markWrite}) async {
    final fahrenheit = await _fahrenheit();
    markWrite();
    await _locator<IWatchProtocol>().sendWeather(
      weather: _sample,
      fahrenheit: fahrenheit,
    );
    return null;
  }

  Future<Object?> _weatherReal({required void Function() markWrite}) async {
    final repository = _locator<IWeatherRepository>();
    final city = repository.readCity();
    final here = repository.readSchedule().source == WeatherSource.here;
    if (!here && city == null) {
      throw StateError('No saved weather city');
    }
    final fetched = here
        ? await repository.fetchHere()
        : await repository.fetch(city: city!);
    final weather = fetched.fold(
      (failure) => throw StateError('Fetch failed: ${failure.messageKey}'),
      (weather) => weather,
    );
    markWrite();
    final sent = await repository.sendToWatch(
      weather: weather,
      automatic: false,
    );
    return {
      'city': weather.city,
      'condition': weather.condition.name,
      'temperature': weather.temperature,
      'sendFailure': sent.fold((failure) => failure.messageKey, (_) => null),
    };
  }

  Future<Object?> _set({
    required ProbeSetting setting,
    required String mode,
    required void Function() markWrite,
  }) async {
    final key = '$_originalPrefix${setting.name}';
    final stored = _preferences.getString(key: key);
    var original = stored == null
        ? null
        : List<Object>.from(jsonDecode(stored) as List);
    final List<Object> values;
    if (mode == 'same') {
      final current = await setting.read();
      if (current == null) {
        throw StateError('Nothing to write for ${setting.name}');
      }
      if (original == null) {
        original = current;
        await _preferences.setString(key: key, value: jsonEncode(current));
      }
      values = current;
    } else if (original == null) {
      throw StateError('Run set_${setting.name}_same first');
    } else {
      values = mode == 'change' ? setting.change(original: original) : original;
    }
    markWrite();
    await setting.write(values: values);
    if (mode == 'restore') {
      await _preferences.remove(key: key);
    }
    return setting.name == 'contact'
        ? null
        : {'original': original, 'written': values};
  }
}
