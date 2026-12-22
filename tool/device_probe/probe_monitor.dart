// ignore_for_file: avoid_print

import 'dart:async';

import 'package:ultima_companion/core/services/watch_link/domain/entities/watch_link_state.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/watch_log_entry.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/watch_session_state.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/watch_log_kind.dart';
import 'package:ultima_companion/core/services/watch_link/domain/watch_session.dart';
import 'package:ultima_companion/core/services/watch_link/domain/watch_traffic_log.dart';
import 'package:ultima_companion/core/services/watch_link/domain/watch_transport.dart';

class ProbeMonitor {
  ProbeMonitor({
    required IWatchTransport transport,
    required IWatchSession session,
    required IWatchTrafficLog log,
  }) : _transport = transport,
       _session = session {
    _link = transport.linkStates.listen(_onLink);
    _state = session.states.listen(_onSession);
    _traffic = log.changes.listen(_onTraffic);
  }

  static const Duration returnLimit = Duration(seconds: 120);
  static const int dropLimit = 2;

  final IWatchTransport _transport;
  final IWatchSession _session;

  final List<DateTime> drops = [];
  final List<DateTime> readies = [];
  final List<({DateTime at, WatchLogKind kind, String text})> traffic = [];

  late final StreamSubscription<WatchLinkState> _link;
  late final StreamSubscription<WatchSessionState> _state;
  late final StreamSubscription<List<WatchLogEntry>> _traffic;
  Timer? _deadline;
  String? abortReason;
  bool expectingDisconnect = false;
  bool _connected = false;
  bool _ready = false;
  int _sequence = -1;

  bool get isAborted => abortReason != null;

  bool get isReady => _session.state.phase.isReady;

  DateTime? readyAfter({required DateTime time}) =>
      readies.where((ready) => ready.isAfter(time)).firstOrNull;

  void say({required String text}) =>
      print('PROBE ${DateTime.now().toIso8601String()} $text');

  Future<void> abort({required String reason}) async {
    if (isAborted) {
      return;
    }
    abortReason = reason;
    _deadline?.cancel();
    say(text: 'ABORT $reason; disconnecting, no further steps');
    expectingDisconnect = true;
    await _transport.disconnect();
  }

  Future<void> dispose() async {
    _deadline?.cancel();
    await _link.cancel();
    await _state.cancel();
    await _traffic.cancel();
  }

  void _onLink(WatchLinkState link) {
    say(text: 'link ${link.status.name} ${link.deviceId ?? ''}');
    if (link.status.isConnected) {
      _connected = true;
      return;
    }
    if (!_connected) {
      return;
    }
    _connected = false;
    if (expectingDisconnect) {
      return;
    }
    drops.add(DateTime.now());
    say(text: 'DROP number ${drops.length}');
    if (drops.length >= dropLimit) {
      unawaited(abort(reason: 'the link dropped twice'));
      return;
    }
    _deadline?.cancel();
    _deadline = Timer(
      returnLimit,
      () => unawaited(abort(reason: 'the watch was not ready within 120 s')),
    );
  }

  void _onSession(WatchSessionState state) {
    say(
      text:
          'session ${state.phase.name} ${state.error?.name ?? ''} '
          'firmware=${state.firmware} mtu=${state.mtu} '
          'battery=${state.battery}',
    );
    final ready = state.phase.isReady;
    if (ready && !_ready) {
      readies.add(DateTime.now());
      _deadline?.cancel();
    }
    _ready = ready;
  }

  void _onTraffic(List<WatchLogEntry> entries) {
    for (final entry
        in entries.takeWhile((e) => e.sequence > _sequence).toList().reversed) {
      _sequence = entry.sequence;
      final text = entry.text.startsWith('fee2 fe ea 20 36 f2')
          ? 'fee2 fe ea 20 36 f2 [contact hidden]'
          : entry.text;
      traffic.add((at: entry.at, kind: entry.kind, text: text));
      say(text: 'log ${entry.kind.name} $text');
    }
  }
}
