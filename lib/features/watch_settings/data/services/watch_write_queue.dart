import 'dart:async';

import 'package:injectable/injectable.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/services/watch_link/domain/entities/watch_session_state.dart';
import '../../../../core/services/watch_link/domain/watch_session.dart';
import '../../../../core/services/watch_link/domain/watch_write_breaker.dart';
import '../../domain/entities/watch_sync_status.dart';
import 'watch_write_entry.dart';

@lazySingleton
class WatchWriteQueue {
  WatchWriteQueue({
    required IWatchSession session,
    required IWatchWriteBreaker breaker,
    @ignoreParam Duration debounce = const Duration(milliseconds: 400),
    @ignoreParam
    List<Duration> retryDelays = const [
      Duration(seconds: 1),
      Duration(seconds: 3),
    ],
    @ignoreParam Duration bootDelay = IWatchWriteBreaker.bootDelay,
  }) : _breaker = breaker,
       _bootDelay = bootDelay,
       _debounce = debounce,
       _retryDelays = retryDelays,
       _ready = session.state.phase.isReady,
       _booted = session.state.phase.isReady {
    _subscription = session.states.listen(_onSession);
  }

  final IWatchWriteBreaker _breaker;
  final Duration _debounce;
  final List<Duration> _retryDelays;
  final Duration _bootDelay;
  final StreamController<WatchSyncStatus> _updates =
      StreamController.broadcast();
  late final StreamSubscription<WatchSessionState> _subscription;

  final Map<String, WatchWriteEntry> _entries = {};
  Timer? _boot;
  bool _ready;
  bool _booted;
  bool _pumping = false;
  int _generation = 0;

  WatchSyncStatus get status => WatchSyncStatus(
    pending: {
      for (final entry in _entries.entries)
        if (!entry.value.failed) entry.key,
    },
    failed: {
      for (final entry in _entries.entries)
        if (entry.value.failed) entry.key,
    },
  );

  /// Starts with the current status, then follows every change.
  Stream<WatchSyncStatus> get statuses => Stream.multi((controller) {
    controller.add(status);
    final subscription = _updates.stream.listen(controller.add);
    controller.onCancel = subscription.cancel;
  });

  bool isQueued({required String key}) => _entries.containsKey(key);

  /// Replaces any earlier write for [key] that has not gone out yet.
  void enqueue({
    required String key,
    required Future<void> Function() write,
    Future<bool> Function()? confirm,
    bool automatic = false,
  }) {
    if (automatic && _entries.containsKey(key)) {
      return;
    }
    if (!automatic) {
      unawaited(_breaker.reset(kind: key));
    }
    final entry = _entries.putIfAbsent(key, WatchWriteEntry.new);
    entry
      ..write = write
      ..confirm = confirm
      ..deferred = automatic || !_ready
      ..failed = false
      ..settled = false
      ..version += 1
      ..timer?.cancel()
      ..timer = Timer(_debounce, () {
        entry.settled = true;
        unawaited(_pump());
      });
    _publish();
  }

  void retryFailed() {
    for (final MapEntry(:key, value: entry) in _entries.entries) {
      if (entry.failed) {
        unawaited(_breaker.reset(kind: key));
        entry
          ..failed = false
          ..settled = true
          ..deferred = !_ready;
      }
    }
    _publish();
    unawaited(_pump());
  }

  Future<void> dispose() async {
    _boot?.cancel();
    for (final entry in _entries.values) {
      entry.timer?.cancel();
    }
    await _subscription.cancel();
    await _updates.close();
  }

  void _onSession(WatchSessionState session) {
    final ready = session.phase.isReady;
    if (ready == _ready) {
      return;
    }
    _ready = ready;
    _generation++;
    _boot?.cancel();
    _booted = false;
    if (ready) {
      _boot = Timer(_bootDelay, () {
        _booted = true;
        unawaited(_pump());
      });
    } else {
      for (final entry in _entries.values) {
        entry.deferred = true;
      }
    }
  }

  Future<void> _pump() async {
    if (_pumping) {
      return;
    }
    _pumping = true;
    try {
      while (_ready) {
        final next = _entries.entries
            .where(
              (e) =>
                  e.value.settled &&
                  !e.value.failed &&
                  (_booted || !e.value.deferred),
            )
            .firstOrNull;
        if (next == null) {
          return;
        }
        await _send(key: next.key, entry: next.value);
      }
    } finally {
      _pumping = false;
    }
  }

  Future<void> _send({
    required String key,
    required WatchWriteEntry entry,
  }) async {
    final generation = _generation;
    final version = entry.version;
    final write = entry.write;
    final confirm = entry.confirm;
    bool current() => generation == _generation && version == entry.version;
    var succeeded = false;
    var wrote = false;
    Future<void> attempts() async {
      for (var attempt = 0; !succeeded; attempt++) {
        try {
          if (attempt > 0 && confirm != null && await confirm()) {
            succeeded = true;
          } else if (current()) {
            wrote = true;
            await write();
            succeeded = true;
          } else {
            return;
          }
        } on Exception {
          if (attempt >= _retryDelays.length || !_ready || !current()) {
            return;
          }
          await Future<void>.delayed(_retryDelays[attempt]);
          if (!current()) {
            return;
          }
        }
      }
    }

    if (entry.deferred) {
      try {
        await _breaker.run(kind: key, write: attempts);
      } on StorageException {
        succeeded = false;
      }
    } else {
      await attempts();
    }
    if (version == entry.version) {
      if (succeeded && generation == _generation) {
        entry.timer?.cancel();
        _entries.remove(key);
      } else if (wrote || generation == _generation) {
        entry.failed = true;
      }
    }
    _publish();
  }

  void _publish() {
    if (!_updates.isClosed) {
      _updates.add(status);
    }
  }
}
