import 'dart:async';

import 'package:ultima_companion/core/services/watch_link/domain/entities/watch_session_state.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/watch_session_phase.dart';
import 'package:ultima_companion/core/services/watch_link/domain/watch_session.dart';

/// A session whose connection the test switches on and off.
class FakeWatchSession implements IWatchSession {
  FakeWatchSession({bool ready = true})
    : _state = WatchSessionState(
        phase: ready ? WatchSessionPhase.ready : WatchSessionPhase.disconnected,
      );

  final StreamController<WatchSessionState> _states =
      StreamController.broadcast();
  WatchSessionState _state;

  @override
  WatchSessionState get state => _state;

  @override
  Stream<WatchSessionState> get states => _states.stream;

  void setReady({required bool ready}) {
    _state = WatchSessionState(
      phase: ready ? WatchSessionPhase.ready : WatchSessionPhase.disconnected,
    );
    _states.add(_state);
  }

  @override
  Future<void> sendRaw({required List<int> frame}) async {}
}
