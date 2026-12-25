import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/core/error/app_exception.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/watch_link_state.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/watch_link_status.dart';
import 'package:ultima_companion/core/services/watch_link/domain/watch_keep_alive.dart';
import 'package:ultima_companion/core/services/watch_link/domain/watch_session.dart';
import 'package:ultima_companion/core/services/watch_link/domain/watch_transport.dart';
import 'package:ultima_companion/features/watch_connection/data/data_sources/local/watch_local_data_source_impl.dart';
import 'package:ultima_companion/features/watch_connection/data/repositories/watch_connection_repository_impl.dart';
import 'package:ultima_companion/features/watch_connection/domain/entities/remembered_watch.dart';

import '../../../../helpers/in_memory_preferences_store.dart';

class _MockTransport extends Mock implements IWatchTransport {}

class _MockSession extends Mock implements IWatchSession {}

class _MockKeepAlive extends Mock implements IWatchKeepAlive {}

void main() {
  late _MockTransport transport;
  late _MockKeepAlive keepAlive;
  late InMemoryPreferencesStore store;
  late WatchConnectionRepositoryImpl repository;

  setUp(() {
    transport = _MockTransport();
    keepAlive = _MockKeepAlive();
    store = InMemoryPreferencesStore();
    repository = WatchConnectionRepositoryImpl(
      transport: transport,
      session: _MockSession(),
      keepAlive: keepAlive,
      local: WatchLocalDataSourceImpl(store: store),
    );
    when(() => transport.linkState).thenReturn(WatchLinkState.disconnected);
    when(
      () => transport.connect(deviceId: any(named: 'deviceId')),
    ).thenAnswer((_) async {});
    when(
      () => transport.reconnect(deviceId: any(named: 'deviceId')),
    ).thenAnswer((_) async {});
    when(transport.disconnect).thenAnswer((_) async {});
    when(keepAlive.start).thenAnswer((_) async {});
    when(keepAlive.stop).thenAnswer((_) async {});
  });

  Future<RememberedWatch?> remembered() async =>
      (await repository.remembered()).getOrElse((_) => null);

  test('a successful connect remembers the watch and keeps it alive', () async {
    await repository.connect(id: 'id', name: 'Watch');

    expect(
      await remembered(),
      const RememberedWatch(id: 'id', name: 'Watch', autoReconnect: true),
    );
    verify(keepAlive.start).called(1);
  });

  test('a failed connect remembers nothing', () async {
    when(
      () => transport.connect(deviceId: any(named: 'deviceId')),
    ).thenThrow(const UnknownException());

    final result = await repository.connect(id: 'id', name: 'Watch');

    expect(result.isLeft(), isTrue);
    expect(await remembered(), isNull);
    verifyNever(keepAlive.start);
  });

  test('reconnects to the remembered watch', () async {
    await repository.connect(id: 'id', name: 'Watch');

    await repository.reconnectLast();

    verify(() => transport.reconnect(deviceId: 'id')).called(1);
  });

  test('a user disconnect turns auto-reconnect off', () async {
    await repository.connect(id: 'id', name: 'Watch');

    await repository.disconnect();
    await repository.reconnectLast();

    expect((await remembered())?.autoReconnect, isFalse);
    verifyNever(() => transport.reconnect(deviceId: any(named: 'deviceId')));
    verify(keepAlive.stop).called(1);
  });

  test('does not restart a link that is already active', () async {
    await repository.connect(id: 'id', name: 'Watch');
    when(() => transport.linkState).thenReturn(
      const WatchLinkState(status: WatchLinkStatus.connected, deviceId: 'id'),
    );

    await repository.reconnectLast();

    verifyNever(() => transport.reconnect(deviceId: any(named: 'deviceId')));
  });

  test('forget removes the watch and disconnects', () async {
    await repository.connect(id: 'id', name: 'Watch');

    await repository.forget();

    expect(await remembered(), isNull);
    verify(transport.disconnect).called(1);
  });

  test('a corrupt stored watch is a failure, not a crash', () async {
    await store.setString(key: WatchLocalDataSourceImpl.key, value: '{');

    final result = await repository.remembered();

    expect(result.isLeft(), isTrue);
  });

  test(
    'reports and requests background freedom through the keep-alive',
    () async {
      when(keepAlive.isUnrestricted).thenAnswer((_) async => false);
      when(keepAlive.requestUnrestricted).thenAnswer((_) async {});

      final unrestricted = await repository.backgroundUnrestricted();
      await repository.requestBackgroundUnrestricted();

      expect(unrestricted.getOrElse((_) => true), isFalse);
      verify(keepAlive.requestUnrestricted).called(1);
    },
  );
}
