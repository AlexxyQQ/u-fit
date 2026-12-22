import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import '../../../../error/app_exception.dart';
import '../../domain/entities/watch_session_state.dart';
import 'moyoung_commands.dart';
import 'moyoung_crc16.dart';
import 'moyoung_frame.dart';
import 'moyoung_session.dart';

class MoYoungFileTransfer {
  MoYoungFileTransfer({
    required MoYoungSession session,
    required this.command,
    required this.data,
    required int blockLength,
    this.inactivity = const Duration(seconds: 30),
    this.settle = defaultSettle,
  }) : _session = session,
       _blockLength = blockLength,
       _generation = session.connectionGeneration {
    _progress = StreamController<double>(
      onListen: () => unawaited(_start()),
      onCancel: cancel,
    );
  }

  final MoYoungSession _session;
  final int command;
  final Uint8List data;
  static const Duration defaultSettle = Duration(seconds: 1);

  final Duration inactivity;
  final Duration settle;
  final int _generation;
  int _blockLength;

  late final StreamController<double> _progress;
  StreamSubscription<MoYoungFrame>? _frames;
  StreamSubscription<WatchSessionState>? _states;
  Timer? _timer;
  Future<void> _work = Future<void>.value();
  bool _hasSentBlock = false;
  bool _isDone = false;
  Future<void>? _abortWork;

  Stream<double> get progress => _progress.stream;

  bool get _canTransfer =>
      !_isDone &&
      _abortWork == null &&
      _session.connectionGeneration == _generation;

  Future<void> cancel() async {
    if (_isDone) {
      return;
    }
    await _abort(
      error: const RequestCancelledException(debugMessage: 'Upload cancelled'),
    );
  }

  Future<void> _start() async {
    _frames = _session.frames.listen(_onFrame);
    _states = _session.states.listen((state) {
      if (!state.phase.isReady) {
        _finish(
          error: const UnknownException(debugMessage: 'Watch disconnected'),
        );
      }
    });
    _restartTimer();
    await _guarded(
      step: () => _session.send(
        command: command,
        payload: MoYoungCommands.u32be(value: data.length),
      ),
    );
  }

  void _onFrame(MoYoungFrame frame) {
    if (!_canTransfer) {
      return;
    }
    if (!_hasSentBlock &&
        frame.isReply(to: MoYoungCommands.deviceInfo, prefix: const [1]) &&
        frame.payload.length >= 3) {
      final length = MoYoungCommands.readU16le(bytes: frame.payload, offset: 1);
      if (length > 0) {
        _blockLength = length;
      }
      return;
    }
    if (frame.command != command) {
      return;
    }
    _restartTimer();
    _work = _work.then(
      (_) => _guarded(step: () => _handle(payload: frame.payload)),
    );
  }

  Future<void> _handle({required List<int> payload}) async {
    if (!_canTransfer) {
      return;
    }
    if (payload.length == 4 && payload[0] == 0xff && payload[1] == 0xff) {
      await _verify(
        received: MoYoungCommands.readU16be(bytes: payload, offset: 2),
      );
      return;
    }
    if (payload.length != 2) {
      await _abort(
        error: const ParseException(debugMessage: 'Unexpected transfer reply'),
      );
      return;
    }
    final start =
        MoYoungCommands.readU16be(bytes: payload, offset: 0) * _blockLength;
    if (start >= data.length) {
      await _abort(
        error: const ParseException(debugMessage: 'Block out of range'),
      );
      return;
    }
    final end = min(start + _blockLength, data.length);
    _hasSentBlock = true;
    await _session.writeFileData(
      block: Uint8List.sublistView(data, start, end),
      shouldContinue: () => _canTransfer,
    );
    if (_canTransfer) {
      _restartTimer();
      _progress.add(end / data.length);
    }
  }

  Future<void> _verify({required int received}) async {
    final isValid = received == MoYoungCrc16.compute(bytes: data);
    await _session.send(
      command: command,
      payload: List.filled(4, isValid ? 0 : 0xff),
    );
    if (!_canTransfer) {
      return;
    }
    if (isValid) {
      await Future<void>.delayed(settle);
      if (!_canTransfer) {
        return;
      }
    }
    _finish(
      error: isValid
          ? null
          : const ParseException(debugMessage: 'Checksum mismatch'),
    );
  }

  Future<void> _abort({required AppException error}) =>
      _abortWork ??= _sendAbort(error: error);

  Future<void> _sendAbort({required AppException error}) async {
    _timer?.cancel();
    try {
      if (_session.connectionGeneration == _generation) {
        await _session.send(command: command, payload: List.filled(4, 0xff));
      }
    } on AppException {
      // The watch may already have disconnected.
    } finally {
      _finish(error: error);
    }
  }

  Future<void> _guarded({required Future<void> Function() step}) async {
    try {
      await step();
    } on AppException catch (e) {
      _finish(error: e);
    }
  }

  void _restartTimer() {
    _timer?.cancel();
    if (_isDone) {
      return;
    }
    _timer = Timer(
      inactivity,
      () => unawaited(
        _abort(
          error: const RequestTimeoutException(debugMessage: 'Upload stalled'),
        ),
      ),
    );
  }

  void _finish({AppException? error}) {
    if (_isDone) {
      return;
    }
    _isDone = true;
    _timer?.cancel();
    unawaited(_frames?.cancel());
    unawaited(_states?.cancel());
    if (error == null) {
      _progress.add(1);
    } else {
      _progress.addError(error);
    }
    unawaited(_progress.close());
  }
}
