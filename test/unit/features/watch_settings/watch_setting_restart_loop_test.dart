import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/core/error/failure.dart';
import 'package:ultima_companion/core/services/watch_link/data/watch_write_breaker_impl.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/watch_option.dart';
import 'package:ultima_companion/core/services/watch_link/domain/watch_settings_protocol.dart';
import 'package:ultima_companion/core/services/watch_link/domain/watch_write_breaker.dart';
import 'package:ultima_companion/features/health/domain/entities/health_day.dart';
import 'package:ultima_companion/features/health/domain/repositories/health_repository.dart';
import 'package:ultima_companion/features/watch_settings/data/repositories/watch_settings_repository_impl.dart';
import 'package:ultima_companion/features/watch_settings/data/services/watch_write_queue.dart';

import '../../../helpers/fake_watch_link.dart';
import '../../../helpers/fake_watch_session.dart';
import '../../../helpers/in_memory_preferences_store.dart';

class _Protocol extends Mock implements IWatchSettingsProtocol {}

class _Health extends Fake implements IHealthRepository {
  @override
  Future<Either<Failure, List<HealthDay>>> sync() async => const Right([]);
}

void main() {
  const option = WatchOption.heartRateInterval;

  late InMemoryPreferencesStore store;
  late _Protocol protocol;
  late FakeWatchLink link;
  late int writes;

  setUp(() {
    store = InMemoryPreferencesStore();
    protocol = _Protocol();
    link = FakeWatchLink(session: FakeWatchSession(ready: false));
    writes = 0;
    when(
      () => protocol.readOption(option: option),
    ).thenAnswer((_) async => [12]);
    when(
      () => protocol.writeOption(
        option: option,
        values: any(named: 'values'),
      ),
    ).thenAnswer((_) async {
      writes++;
      link.reboot();
      return [0];
    });
  });

  WatchSettingsRepositoryImpl start(FakeAsync async) =>
      WatchSettingsRepositoryImpl(
        protocol: protocol,
        health: _Health(),
        store: store,
        writeQueue: WatchWriteQueue(
          session: link.session,
          breaker: WatchWriteBreakerImpl(
            transport: link,
            preferences: store,
            clock: async.getClock(DateTime(2026)).now,
          ),
        ),
      );

  void readOften({
    required FakeAsync async,
    required WatchSettingsRepositoryImpl repository,
  }) {
    for (var i = 0; i < 20; i++) {
      unawaited(repository.readOption(option: option));
      async.elapse(const Duration(minutes: 1));
    }
  }

  test('an automatic write that reboots the watch is not repeated', () {
    fakeAsync((async) {
      final repository = start(async);
      link.attach();

      readOften(async: async, repository: repository);

      expect(writes, 1);
    });
  });

  test('the bound survives app restarts', () {
    fakeAsync((async) {
      link.attach();

      for (var run = 0; run < 5; run++) {
        readOften(async: async, repository: start(async));
      }

      expect(writes, IWatchWriteBreaker.strikeLimit);
    });
  });

  test('a setting changed while away is delivered once', () {
    fakeAsync((async) {
      final repository = start(async);
      unawaited(repository.setOption(option: option, values: [2]));
      async.elapse(const Duration(minutes: 1));
      expect(writes, 0);

      link.attach();
      async.elapse(const Duration(minutes: 10));

      expect(writes, 1);
    });
  });
}
