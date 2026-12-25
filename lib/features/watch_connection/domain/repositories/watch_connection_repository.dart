import '../../../../core/error/typedef.dart';
import '../../../../core/services/watch_link/domain/entities/discovered_watch.dart';
import '../../../../core/services/watch_link/domain/entities/watch_link_state.dart';
import '../../../../core/services/watch_link/domain/entities/watch_session_state.dart';
import '../entities/remembered_watch.dart';

abstract interface class IWatchConnectionRepository {
  ResultFuture<Stream<List<DiscoveredWatch>>> startScan({
    required Duration timeout,
  });

  ResultFuture<void> stopScan();

  Stream<WatchLinkState> get linkStates;

  Stream<WatchSessionState> get sessionStates;

  ResultFuture<void> connect({required String id, required String name});

  ResultFuture<void> disconnect();

  ResultFuture<void> reconnectLast();

  ResultFuture<void> forget();

  ResultFuture<RememberedWatch?> remembered();

  ResultFuture<bool> backgroundUnrestricted();

  ResultFuture<void> requestBackgroundUnrestricted();
}
