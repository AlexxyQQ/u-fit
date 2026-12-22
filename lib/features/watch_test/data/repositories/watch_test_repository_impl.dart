import 'package:injectable/injectable.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/error/guard.dart';
import '../../../../core/error/typedef.dart';
import '../../../../core/services/watch_link/data/moyoung/moyoung_frame_codec.dart';
import '../../../../core/services/watch_link/domain/entities/watch_log_entry.dart';
import '../../../../core/services/watch_link/domain/watch_session.dart';
import '../../../../core/services/watch_link/domain/watch_traffic_log.dart';
import '../../domain/repositories/watch_test_repository.dart';

@LazySingleton(as: IWatchTestRepository)
class WatchTestRepositoryImpl implements IWatchTestRepository {
  const WatchTestRepositoryImpl({
    required IWatchSession session,
    required IWatchTrafficLog log,
  }) : _session = session,
       _log = log;

  final IWatchSession _session;
  final IWatchTrafficLog _log;

  @override
  Stream<List<WatchLogEntry>> get logEntries => _log.changes;

  @override
  void clearLog() => _log.clear();

  @override
  ResultFuture<void> sendRawFrame({required String hex}) => guard(() async {
    final frame = MoYoungFrameCodec.parseHex(text: hex);
    if (frame == null || !_session.state.phase.isReady) {
      throw const ValidationException(debugMessage: 'Frame cannot be sent');
    }
    await _session.sendRaw(frame: frame);
  });
}
