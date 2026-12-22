import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/watch_link_state.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/watch_link_status.dart';
import 'package:ultima_companion/core/services/watch_link/domain/watch_transport.dart';

import 'fake_watch_session.dart';

class FakeWatchLink extends Fake implements IWatchTransport {
  FakeWatchLink({required this.session});

  static const Duration reconnectDelay = Duration(seconds: 5);

  final FakeWatchSession session;
  final StreamController<WatchLinkState> _links = StreamController.broadcast();
  WatchLinkState _latest = WatchLinkState.disconnected;
  int drops = 0;

  @override
  Stream<WatchLinkState> get linkStates => Stream.multi((controller) {
    controller.add(_latest);
    final subscription = _links.stream.listen(controller.add);
    controller.onCancel = subscription.cancel;
  });

  void attach() {
    _emit(status: WatchLinkStatus.connected);
    session.setReady(ready: true);
  }

  void drop() {
    drops++;
    _emit(status: WatchLinkStatus.connecting);
    session.setReady(ready: false);
  }

  void reboot() {
    drop();
    Timer(reconnectDelay, attach);
  }

  void disconnectByUser() {
    _emit(status: WatchLinkStatus.disconnecting);
    _emit(status: WatchLinkStatus.disconnected);
    session.setReady(ready: false);
  }

  void _emit({required WatchLinkStatus status}) {
    _latest = WatchLinkState(status: status, deviceId: 'watch');
    _links.add(_latest);
  }
}
