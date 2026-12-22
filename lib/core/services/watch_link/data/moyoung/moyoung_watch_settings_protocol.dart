import 'package:flutter/foundation.dart' show listEquals;
import 'package:injectable/injectable.dart';

import '../../../../error/app_exception.dart';
import '../../domain/entities/watch_alarm.dart';
import '../../domain/entities/watch_contact.dart';
import '../../domain/enums/watch_option.dart';
import '../../domain/watch_settings_protocol.dart';
import 'moyoung_commands.dart';
import 'moyoung_options.dart';
import 'moyoung_session.dart';

@LazySingleton(as: IWatchSettingsProtocol)
class MoYoungWatchSettingsProtocol implements IWatchSettingsProtocol {
  MoYoungWatchSettingsProtocol({required MoYoungSession session})
    : _session = session;

  final MoYoungSession _session;

  @override
  Future<List<int>> readOption({required WatchOption option}) async {
    final query = MoYoungOptions.query(option: option);
    if (query == null) {
      throw const ValidationException(debugMessage: 'Option is write only');
    }
    final payload = await _ask(query);
    return MoYoungOptions.decode(
      option: option,
      data: payload.sublist(query.prefix.length),
    );
  }

  @override
  Future<List<int>> writeOption({
    required WatchOption option,
    required List<int> values,
  }) async {
    final generation = await _write(
      MoYoungOptions.write(option: option, values: values),
    );
    if (MoYoungOptions.query(option: option) == null) {
      return values;
    }
    final actual = await readOption(option: option);
    // The watch counts the cups drunk itself, so that last value may differ.
    final sent = option == WatchOption.drinkWater ? 4 : values.length;
    _confirm(
      generation: generation,
      matches: listEquals(actual.sublist(0, sent), values.sublist(0, sent)),
    );
    return actual;
  }

  @override
  Future<List<WatchAlarm>> readAlarms() async =>
      MoYoungOptions.alarms(payload: await _ask(MoYoungOptions.alarmsQuery));

  @override
  Future<List<WatchAlarm>> saveAlarm({required WatchAlarm alarm}) async {
    final generation = await _write(
      MoYoungOptions.saveAlarm(alarm: alarm, now: DateTime.now()),
    );
    final alarms = await readAlarms();
    _confirm(generation: generation, matches: alarms.contains(alarm));
    return alarms;
  }

  @override
  Future<List<WatchAlarm>> deleteAlarm({required int id}) async {
    final generation = await _write(MoYoungOptions.deleteAlarm(id: id));
    final alarms = await readAlarms();
    _confirm(
      generation: generation,
      matches: alarms.every((alarm) => alarm.id != id),
    );
    return alarms;
  }

  @override
  Future<void> saveContact({required WatchContact contact}) =>
      _write(MoYoungOptions.saveContact(contact: contact));

  @override
  Future<void> deleteContact({required int id}) =>
      _write(MoYoungOptions.deleteContact(id: id));

  @override
  Future<void> findWatch() => _write((command: 0x61, payload: const []));

  Future<List<int>> _ask(MoYoungQuery query) async {
    _session.requireReady();
    final reply = await _session.request(
      command: query.command,
      payload: query.payload,
      matches: (frame) =>
          frame.isReply(to: query.command, prefix: query.prefix) &&
          frame.payload.length > query.prefix.length,
      timeout: MoYoungSession.optionalTimeout,
    );
    return reply.payload;
  }

  /// Returns the connection the write went to.
  Future<int> _write(MoYoungWrite write) async {
    _session.requireReady();
    final generation = _session.connectionGeneration;
    await _session.send(command: write.command, payload: write.payload);
    return generation;
  }

  void _confirm({required int generation, required bool matches}) {
    if (generation != _session.connectionGeneration || !matches) {
      throw const UnknownException(debugMessage: 'Watch did not confirm');
    }
  }

  @override
  Future<int> readTimeFormat() => _readBinary(command: 0x27);

  @override
  Future<int> setTimeFormat({required int value}) =>
      _setBinary(command: 0x17, value: value, read: readTimeFormat);

  @override
  Future<int> readUnits() => _readBinary(command: 0x2a);

  @override
  Future<int> setUnits({required int value}) =>
      _setBinary(command: 0x1a, value: value, read: readUnits);

  Future<int> _readBinary({required int command}) async {
    final value = await _readFirstByte(command: command);
    if (value != 0 && value != 1) {
      throw const ParseException(debugMessage: 'Invalid binary setting');
    }
    return value;
  }

  Future<int> _setBinary({
    required int command,
    required int value,
    required Future<int> Function() read,
  }) async {
    if (value != 0 && value != 1) {
      throw const ValidationException(debugMessage: 'Invalid binary setting');
    }
    _session.requireReady();
    final generation = _session.connectionGeneration;
    await _session.send(command: command, payload: [value]);
    if (generation != _session.connectionGeneration) {
      throw const UnknownException(debugMessage: 'Watch connection changed');
    }
    final actual = await read();
    if (generation != _session.connectionGeneration || actual != value) {
      throw const UnknownException(
        debugMessage: 'Watch did not confirm setting',
      );
    }
    return actual;
  }

  @override
  Future<({int current, Set<int> supported})> readLanguage() async {
    _session.requireReady();
    final reply = await _session.request(
      command: 0x2b,
      matches: (frame) => frame.command == 0x2b,
      timeout: MoYoungSession.optionalTimeout,
    );
    final payload = reply.payload;
    if (payload.isEmpty || (payload.length - 1) % 4 != 0) {
      throw const ParseException(debugMessage: 'Invalid language reply');
    }
    final supported = <int>{
      for (var index = 1; index < payload.length; index += 4)
        for (var bit = 0; bit < 32; bit++)
          if (payload[index + 3 - bit ~/ 8] & (1 << (bit % 8)) != 0)
            ((index - 1) ~/ 4) * 32 + bit,
    };
    return (current: payload.first, supported: Set.unmodifiable(supported));
  }

  @override
  Future<({int current, Set<int> supported})> setLanguage({
    required int value,
  }) async {
    final generation = _session.connectionGeneration;
    final available = await readLanguage();
    if (generation != _session.connectionGeneration ||
        !available.supported.contains(value) ||
        value > 255) {
      throw const ValidationException(debugMessage: 'Language unavailable');
    }
    if (available.current == value) {
      return available;
    }
    await _session.send(command: 0x1b, payload: [value]);
    final confirmed = await readLanguage();
    if (generation != _session.connectionGeneration ||
        confirmed.current != value) {
      throw const UnknownException(
        debugMessage: 'Watch did not confirm language',
      );
    }
    return confirmed;
  }

  @override
  Future<int> readDisplayTime() => _readFirstByte(command: 0x8d);

  Future<int> _readFirstByte({required int command}) async {
    _session.requireReady();
    final reply = await _session.request(
      command: command,
      matches: (frame) => frame.command == command,
      timeout: MoYoungSession.optionalTimeout,
    );
    if (reply.payload.isEmpty) {
      throw const ParseException(debugMessage: 'Empty watch setting reply');
    }
    return reply.payload.first;
  }

  @override
  Future<int> setDisplayTime({required int seconds}) async {
    if (seconds < 5 || seconds > 30 || seconds % 5 != 0) {
      throw const ValidationException(debugMessage: 'Invalid display timeout');
    }
    _session.requireReady();
    final generation = _session.connectionGeneration;
    await _session.send(command: 0x7d, payload: [seconds]);
    if (generation != _session.connectionGeneration) {
      throw const UnknownException(debugMessage: 'Watch connection changed');
    }
    final actual = await readDisplayTime();
    if (generation != _session.connectionGeneration || actual != seconds) {
      throw const UnknownException(
        debugMessage: 'Watch did not confirm display timeout',
      );
    }
    return actual;
  }

  @override
  Future<int> readStepGoal() async {
    _session.requireReady();
    final reply = await _session.request(
      command: 0x26,
      matches: (frame) => frame.command == 0x26,
    );
    return parseStepGoal(payload: reply.payload);
  }

  static int parseStepGoal({required List<int> payload}) {
    if (payload.length == 2) {
      return MoYoungCommands.readU16le(bytes: payload, offset: 0);
    }
    if (payload.length != 4) {
      throw const ParseException(debugMessage: 'Invalid step goal reply');
    }
    if (payload[3] != 0) {
      throw const ParseException(debugMessage: 'Unsupported step goal reply');
    }
    return payload[0] | (payload[1] << 8) | (payload[2] << 16);
  }

  @override
  Future<int> setStepGoal({required int steps}) async {
    if (steps < 1000 || steps > 50000 || steps % 1000 != 0) {
      throw const ValidationException(debugMessage: 'Invalid step goal');
    }
    _session.requireReady();
    final generation = _session.connectionGeneration;
    await _session.send(
      command: 0x16,
      payload: MoYoungCommands.u32be(value: steps),
    );
    if (generation != _session.connectionGeneration) {
      throw const UnknownException(debugMessage: 'Watch connection changed');
    }
    final actual = await readStepGoal();
    if (generation != _session.connectionGeneration || actual != steps) {
      throw const UnknownException(
        debugMessage: 'Watch did not confirm step goal',
      );
    }
    return actual;
  }
}
