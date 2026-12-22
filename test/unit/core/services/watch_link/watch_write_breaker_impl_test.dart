import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ultima_companion/core/services/watch_link/data/watch_write_breaker_impl.dart';
import 'package:ultima_companion/core/services/watch_link/domain/watch_write_breaker.dart';

import '../../../../helpers/fake_watch_link.dart';
import '../../../../helpers/fake_watch_session.dart';
import '../../../../helpers/in_memory_preferences_store.dart';

void main() {
  const kind = 'weather';

  late InMemoryPreferencesStore store;

  setUp(() => store = InMemoryPreferencesStore());

  void run(
    void Function(
      FakeAsync async,
      FakeWatchLink link,
      WatchWriteBreakerImpl Function() breaker,
    )
    body,
  ) {
    fakeAsync((async) {
      final link = FakeWatchLink(session: FakeWatchSession(ready: false));
      body(
        async,
        link,
        () => WatchWriteBreakerImpl(
          transport: link,
          preferences: store,
          clock: async.getClock(DateTime(2026)).now,
        ),
      );
    });
  }

  void send({
    required FakeAsync async,
    required WatchWriteBreakerImpl breaker,
    required List<bool> results,
  }) {
    unawaited(breaker.run(kind: kind, write: () async {}).then(results.add));
    async.flushMicrotasks();
  }

  test('two drops just after a send hold the kind', () {
    run((async, link, create) {
      final breaker = create();
      final results = <bool>[];
      for (var i = 0; i < 3; i++) {
        link.attach();
        async.flushMicrotasks();
        send(async: async, breaker: breaker, results: results);
        async.elapse(const Duration(seconds: 5));
        link.drop();
        async.flushMicrotasks();
      }

      expect(results, [true, true, false]);
      expect(breaker.isHeld(kind: kind), isTrue);
    });
  });

  test('a clean window forgets an earlier drop', () {
    run((async, link, create) {
      final breaker = create();
      final results = <bool>[];
      link.attach();
      async.flushMicrotasks();
      send(async: async, breaker: breaker, results: results);
      link.drop();
      async.flushMicrotasks();

      link.attach();
      async.flushMicrotasks();
      send(async: async, breaker: breaker, results: results);
      async.elapse(IWatchWriteBreaker.window);
      link.drop();
      async.flushMicrotasks();

      expect(store.values, isEmpty);
      expect(breaker.isHeld(kind: kind), isFalse);
    });
  });

  test('a disconnect the user asked for is not a drop', () {
    run((async, link, create) {
      final breaker = create();
      final results = <bool>[];
      for (var i = 0; i < 3; i++) {
        link.attach();
        async.flushMicrotasks();
        send(async: async, breaker: breaker, results: results);
        link.disconnectByUser();
        async.flushMicrotasks();
      }

      expect(results, [true, true, true]);
      expect(store.values, isEmpty);
    });
  });

  test('a process that dies inside the window counts as a drop', () {
    run((async, link, create) {
      final results = <bool>[];
      for (var i = 0; i < 3; i++) {
        send(async: async, breaker: create(), results: results);
      }

      expect(results, [true, true, false]);
      expect(create().isHeld(kind: kind), isTrue);
    });
  });

  test('a normal shutdown does not count', () {
    run((async, link, create) {
      final breaker = create();
      send(async: async, breaker: breaker, results: []);
      unawaited(breaker.settle());
      async.flushMicrotasks();

      expect(store.values, isEmpty);
    });
  });

  test('reset lifts the hold', () {
    run((async, link, create) {
      store.values['${WatchWriteBreakerImpl.keyPrefix}$kind'] = '2';
      final breaker = create();
      expect(breaker.isHeld(kind: kind), isTrue);

      unawaited(breaker.reset(kind: kind));
      async.flushMicrotasks();

      expect(breaker.isHeld(kind: kind), isFalse);
    });
  });
}
