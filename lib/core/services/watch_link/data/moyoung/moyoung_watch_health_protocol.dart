import 'package:injectable/injectable.dart';

import '../../../../error/app_exception.dart';
import '../../domain/entities/health_records.dart';
import '../../domain/enums/spot_kind.dart';
import '../../domain/enums/watch_characteristic.dart';
import '../../domain/watch_health_protocol.dart';
import '../../domain/watch_transport.dart';
import 'moyoung_health.dart';
import 'moyoung_session.dart';

@LazySingleton(as: IWatchHealthProtocol)
class MoYoungWatchHealthProtocol implements IWatchHealthProtocol {
  MoYoungWatchHealthProtocol({
    required MoYoungSession session,
    required IWatchTransport transport,
  }) : _session = session,
       _transport = transport;

  static const int _extended = 0xb6;
  static const int _history = 0x33;
  static const int _sleepToday = 0x32;
  static const int _heartRate = 0x35;
  static const int _spot = 0xab;
  static const int _stress = 0xb9;
  static const List<int> _stressDay = [0x11, 0x03];

  final MoYoungSession _session;
  final IWatchTransport _transport;

  /// Extended record kinds this connection has not answered.
  final Set<int> _silent = {};
  int _generation = -1;

  @override
  Future<ActivityTotals?> readActivity({required int daysAgo}) async {
    _session.requireReady();
    if (daysAgo == 0) {
      return MoYoungHealth.compactActivity(
        data: await _transport.read(characteristic: WatchCharacteristic.steps),
      );
    }
    final extended = await _askExtended(kind: 0, prefix: [daysAgo]);
    if (extended != null) {
      return MoYoungHealth.extendedActivity(data: extended);
    }
    if (daysAgo > 2) {
      return null;
    }
    final data = await _ask(command: _history, prefix: [daysAgo]);
    return data == null ? null : MoYoungHealth.compactActivity(data: data);
  }

  @override
  Future<List<SleepSegment>?> readSleep({required int daysAgo}) async {
    _session.requireReady();
    final extended = await _askExtended(kind: 1, prefix: [daysAgo]);
    if (extended != null) {
      return MoYoungHealth.packedSleep(data: extended);
    }
    final data = switch (daysAgo) {
      0 => await _ask(command: _sleepToday),
      1 || 2 => await _ask(command: _history, prefix: [daysAgo + 2]),
      _ => null,
    };
    return data == null ? null : MoYoungHealth.compactSleep(data: data);
  }

  @override
  Future<List<int>?> readHeartRate({required int daysAgo}) async {
    _session.requireReady();
    final samples = <int>[];
    // A day arrives in four six-hour parts.
    for (var part = 0; part < 4; part++) {
      var data = await _askExtended(kind: 2, prefix: [daysAgo, part]);
      if (data == null && daysAgo <= 1) {
        data = await _ask(command: _heartRate, prefix: [daysAgo * 4 + part]);
      }
      if (data == null) {
        return null;
      }
      samples.addAll(MoYoungHealth.heartRate(data: data));
    }
    return samples;
  }

  @override
  Future<List<int>?> readStress({required int daysAgo}) async {
    _session.requireReady();
    if (daysAgo > 1) {
      return null;
    }
    final data = await _ask(command: _stress, prefix: [..._stressDay, daysAgo]);
    return data == null ? null : MoYoungHealth.stress(data: data);
  }

  @override
  Future<List<SpotReading>?> readSpot({required SpotKind kind}) async {
    _session.requireReady();
    final data = await _ask(command: _spot, prefix: [kind.code]);
    return data == null ? null : MoYoungHealth.spot(kind: kind, data: data);
  }

  Future<List<int>?> _askExtended({
    required int kind,
    required List<int> prefix,
  }) async {
    if (_generation != _session.connectionGeneration) {
      _generation = _session.connectionGeneration;
      _silent.clear();
    }
    if (_silent.contains(kind)) {
      return null;
    }
    final data = await _ask(command: _extended, prefix: [kind, ...prefix]);
    if (data == null) {
      _silent.add(kind);
    }
    return data;
  }

  /// The query payload is also the start of the reply.
  Future<List<int>?> _ask({
    required int command,
    List<int> prefix = const [],
  }) async {
    try {
      final reply = await _session.request(
        command: command,
        payload: prefix,
        matches: (frame) => frame.isReply(to: command, prefix: prefix),
        timeout: MoYoungSession.optionalTimeout,
      );
      return reply.payload.sublist(prefix.length);
    } on RequestTimeoutException {
      return null;
    }
  }
}
