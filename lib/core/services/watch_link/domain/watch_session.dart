import 'entities/watch_session_state.dart';

abstract interface class IWatchSession {
  WatchSessionState get state;

  Stream<WatchSessionState> get states;

  Future<void> sendRaw({required List<int> frame});
}
