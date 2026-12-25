import 'dart:async';

import 'package:injectable/injectable.dart';

import '../../core/services/watch_link/domain/watch_write_breaker.dart';
import '../../features/health/domain/usecases/observe_health_history_use_case.dart';
import '../../features/health/domain/usecases/sync_health_history_use_case.dart';
import '../../features/watch_connection/domain/usecases/observe_watch_session_use_case.dart';

@lazySingleton
class WatchBackgroundSync {
  WatchBackgroundSync({
    required ObserveWatchSessionUseCase observeSession,
    required SyncHealthHistoryUseCase syncHistory,
    required ObserveHealthHistoryUseCase observeHistory,
    @ignoreParam DateTime Function() clock = DateTime.now,
  }) : _observeSession = observeSession,
       _syncHistory = syncHistory,
       _observeHistory = observeHistory,
       _clock = clock;

  static const Duration interval = Duration(minutes: 15);
  static const Duration reconnectGap = Duration(minutes: 5);
  static const Duration retryAfter = Duration(minutes: 2);

  final ObserveWatchSessionUseCase _observeSession;
  final SyncHealthHistoryUseCase _syncHistory;
  final ObserveHealthHistoryUseCase _observeHistory;
  final DateTime Function() _clock;

  final List<StreamSubscription<Object?>> _subscriptions = [];
  Timer? _boot;
  Timer? _tick;
  Timer? _retry;
  bool _ready = false;
  bool _booted = false;
  bool _running = false;
  bool _lastSucceeded = false;
  DateTime? _last;

  void start() {
    if (_subscriptions.isNotEmpty) {
      return;
    }
    _subscriptions.addAll([
      _observeSession().listen(
        (session) => _onSession(ready: session.phase.isReady),
      ),
      _observeHistory().listen((_) => _recordSync(succeeded: true)),
    ]);
  }

  void _onSession({required bool ready}) {
    if (ready == _ready) {
      if (ready && _booted) {
        unawaited(_syncIfDue(gap: interval));
      }
      return;
    }
    _ready = ready;
    _booted = false;
    _boot?.cancel();
    _tick?.cancel();
    _retry?.cancel();
    if (!ready) {
      return;
    }
    _boot = Timer(IWatchWriteBreaker.bootDelay, () {
      _booted = true;
      unawaited(_syncIfDue(gap: reconnectGap));
      _tick = Timer.periodic(
        interval,
        (_) => unawaited(_syncIfDue(gap: interval)),
      );
    });
  }

  Future<void> _syncIfDue({required Duration gap}) async {
    final last = _last;
    final wait = _lastSucceeded ? gap : retryAfter;
    if (_running || (last != null && _clock().difference(last) < wait)) {
      return;
    }
    _running = true;
    try {
      final result = await _syncHistory();
      _recordSync(succeeded: result.isRight());
      if (result.isLeft() && _ready) {
        _retry?.cancel();
        _retry = Timer(
          retryAfter,
          () => unawaited(_syncIfDue(gap: reconnectGap)),
        );
      }
    } finally {
      _running = false;
    }
  }

  void _recordSync({required bool succeeded}) {
    _last = _clock();
    _lastSucceeded = succeeded;
  }

  @disposeMethod
  Future<void> dispose() async {
    _boot?.cancel();
    _tick?.cancel();
    _retry?.cancel();
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    _subscriptions.clear();
  }
}
