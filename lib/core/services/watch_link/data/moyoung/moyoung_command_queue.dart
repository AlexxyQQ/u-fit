import 'dart:async';

import '../../../../error/app_exception.dart';

class MoYoungCommandQueue {
  MoYoungCommandQueue({this.timeout = const Duration(seconds: 5)});

  final Duration timeout;
  Future<void> _tail = Future<void>.value();
  int _generation = 0;

  Future<void> run({
    required Future<void> Function() task,
    required Duration pause,
  }) {
    final generation = _generation;
    final result = _tail.then((_) async {
      if (generation != _generation) {
        throw const UnknownException(debugMessage: 'Command was dropped');
      }
      await task().timeout(
        timeout,
        onTimeout: () => throw const RequestTimeoutException(
          debugMessage: 'Write did not finish',
        ),
      );
    });
    _tail = result.then(
      (_) => Future<void>.delayed(pause),
      onError: (Object _) {},
    );
    return result;
  }

  void clear() => _generation++;
}
