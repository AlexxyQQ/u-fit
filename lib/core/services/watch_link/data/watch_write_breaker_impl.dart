import 'dart:async';

import 'package:injectable/injectable.dart';

import '../../../error/app_exception.dart';
import '../../../storage/key_value_stores.dart';
import '../../logger/data/app_logger.dart';
import '../domain/entities/watch_link_state.dart';
import '../domain/enums/watch_link_status.dart';
import '../domain/watch_transport.dart';
import '../domain/watch_write_breaker.dart';
import 'watch_write_attempt.dart';

@LazySingleton(as: IWatchWriteBreaker)
class WatchWriteBreakerImpl implements IWatchWriteBreaker {
  WatchWriteBreakerImpl({
    required IWatchTransport transport,
    required IPreferencesStore preferences,
    @ignoreParam DateTime Function() clock = DateTime.now,
  }) : _preferences = preferences,
       _clock = clock {
    transport.linkStates.listen(_onLink);
  }

  static const String keyPrefix = 'watch_breaker.';
  static const String _openMark = '+';

  final IPreferencesStore _preferences;
  final DateTime Function() _clock;
  final Map<String, WatchWriteAttempt> _open = {};
  final StreamController<void> _changes = StreamController.broadcast();
  bool _linked = false;

  @override
  Stream<void> get changes => _changes.stream;

  @override
  bool isHeld({required String kind}) =>
      _strikes(kind: kind) >= IWatchWriteBreaker.strikeLimit;

  @override
  Future<bool> run({
    required String kind,
    required Future<void> Function() write,
  }) async {
    if (isHeld(kind: kind)) {
      return false;
    }
    final strikes = _strikes(kind: kind);
    final attempt = WatchWriteAttempt();
    _open.remove(kind)?.timer?.cancel();
    _open[kind] = attempt;
    await _preferences.setString(
      key: '$keyPrefix$kind',
      value: '$strikes$_openMark',
    );
    try {
      await write();
    } finally {
      if (identical(_open[kind], attempt)) {
        attempt
          ..finishedAt = _clock()
          ..timer = Timer(
            IWatchWriteBreaker.window,
            () => unawaited(reset(kind: kind)),
          );
      }
    }
    return true;
  }

  @override
  Future<void> reset({required String kind}) => _close(kind: kind, strikes: 0);

  @override
  Future<void> settle() => Future.wait([
    for (final kind in [..._open.keys])
      _close(
        kind: kind,
        strikes: _strikes(kind: kind),
      ),
  ]);

  int _strikes({required String kind}) {
    final stored = _preferences.getString(key: '$keyPrefix$kind');
    if (stored == null) {
      return 0;
    }
    final interrupted = stored.endsWith(_openMark);
    final count =
        int.tryParse(
          interrupted ? stored.substring(0, stored.length - 1) : stored,
        ) ??
        0;
    return interrupted && !_open.containsKey(kind) ? count + 1 : count;
  }

  void _onLink(WatchLinkState link) {
    switch (link.status) {
      case WatchLinkStatus.connected:
        _linked = true;
      case WatchLinkStatus.connecting:
        if (_linked) {
          _linked = false;
          _onDrop();
        }
      case WatchLinkStatus.disconnecting:
      case WatchLinkStatus.disconnected:
        if (_linked) {
          _linked = false;
          unawaited(settle());
        }
    }
  }

  void _onDrop() {
    final now = _clock();
    for (final MapEntry(key: kind, value: attempt) in _open.entries.toList()) {
      final finished = attempt.finishedAt;
      final late =
          finished != null &&
          now.difference(finished) > IWatchWriteBreaker.window;
      unawaited(
        _close(
          kind: kind,
          strikes: late ? 0 : _strikes(kind: kind) + 1,
        ),
      );
    }
  }

  Future<void> _close({required String kind, required int strikes}) async {
    final open = _open.remove(kind);
    open?.timer?.cancel();
    final key = '$keyPrefix$kind';
    if (open == null && _preferences.getString(key: key) == null) {
      return;
    }
    try {
      final saved = strikes == 0
          ? _preferences.remove(key: key)
          : _preferences.setString(key: key, value: '$strikes');
      _changes.add(null);
      await saved;
    } on StorageException catch (e) {
      AppLogger.warning('Breaker mark not saved', error: e, name: 'Breaker');
    }
  }
}
