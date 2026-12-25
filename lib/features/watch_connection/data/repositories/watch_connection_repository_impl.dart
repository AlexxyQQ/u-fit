import 'package:injectable/injectable.dart';

import '../../../../core/error/guard.dart';
import '../../../../core/error/typedef.dart';
import '../../../../core/services/watch_link/domain/entities/discovered_watch.dart';
import '../../../../core/services/watch_link/domain/entities/watch_link_state.dart';
import '../../../../core/services/watch_link/domain/entities/watch_session_state.dart';
import '../../../../core/services/watch_link/domain/watch_keep_alive.dart';
import '../../../../core/services/watch_link/domain/watch_session.dart';
import '../../../../core/services/watch_link/domain/watch_transport.dart';
import '../../domain/entities/remembered_watch.dart';
import '../../domain/repositories/watch_connection_repository.dart';
import '../data_sources/local/watch_local_data_source.dart';
import '../models/remembered_watch_model.dart';

@LazySingleton(as: IWatchConnectionRepository)
class WatchConnectionRepositoryImpl implements IWatchConnectionRepository {
  const WatchConnectionRepositoryImpl({
    required IWatchTransport transport,
    required IWatchSession session,
    required IWatchKeepAlive keepAlive,
    required IWatchLocalDataSource local,
  }) : _transport = transport,
       _session = session,
       _keepAlive = keepAlive,
       _local = local;

  final IWatchTransport _transport;
  final IWatchSession _session;
  final IWatchKeepAlive _keepAlive;
  final IWatchLocalDataSource _local;

  @override
  Stream<WatchLinkState> get linkStates => _transport.linkStates;

  @override
  Stream<WatchSessionState> get sessionStates => _session.states;

  @override
  ResultFuture<Stream<List<DiscoveredWatch>>> startScan({
    required Duration timeout,
  }) => guard(() => _transport.startScan(timeout: timeout));

  @override
  ResultFuture<void> stopScan() => guard(_transport.stopScan);

  @override
  ResultFuture<void> connect({required String id, required String name}) =>
      guard(() async {
        await _transport.connect(deviceId: id);
        await _local.write(
          watch: RememberedWatchModel(id: id, name: name),
        );
        await _keepAlive.start();
      });

  @override
  ResultFuture<void> disconnect() => guard(() async {
    final watch = _local.read();
    if (watch != null) {
      await _local.write(watch: watch.copyWith(autoReconnect: false));
    }
    await _release();
  });

  @override
  ResultFuture<void> reconnectLast() => guard(() async {
    final watch = _local.read();
    if (watch == null ||
        !watch.autoReconnect ||
        _transport.linkState.status.isActive) {
      return;
    }
    await _transport.reconnect(deviceId: watch.id);
    await _keepAlive.start();
  });

  @override
  ResultFuture<void> forget() => guard(() async {
    await _local.clear();
    await _release();
  });

  @override
  ResultFuture<RememberedWatch?> remembered() =>
      guard(() async => _local.read()?.toEntity());

  @override
  ResultFuture<bool> backgroundUnrestricted() =>
      guard(_keepAlive.isUnrestricted);

  @override
  ResultFuture<void> requestBackgroundUnrestricted() =>
      guard(_keepAlive.requestUnrestricted);

  Future<void> _release() async {
    await _transport.disconnect();
    await _keepAlive.stop();
  }
}
