import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ultima_companion/core/error/app_exception.dart';
import 'package:ultima_companion/core/services/watch_link/data/watch_write_breaker_impl.dart';
import 'package:ultima_companion/core/services/watch_link/domain/watch_write_breaker.dart';
import 'package:ultima_companion/features/watch_settings/data/services/watch_write_queue.dart';

import '../../../helpers/fake_watch_link.dart';
import '../../../helpers/fake_watch_session.dart';
import '../../../helpers/in_memory_preferences_store.dart';

void main() {
  const debounce = Duration(milliseconds: 400);

  late FakeWatchSession session;
  late List<String> sent;
  late InMemoryPreferencesStore store;

  WatchWriteQueue queue() => WatchWriteQueue(
    session: session,
    breaker: WatchWriteBreakerImpl(
      transport: FakeWatchLink(session: session),
      preferences: store,
    ),
  );

  Future<void> Function() write(String label) =>
      () async => sent.add(label);

  setUp(() {
    session = FakeWatchSession();
    sent = [];
    store = InMemoryPreferencesStore();
  });

  test('sends only the latest value of a setting', () {
    fakeAsync((async) {
      final q = queue()
        ..enqueue(key: 'a', write: write('a1'))
        ..enqueue(key: 'a', write: write('a2'));
      async.elapse(debounce);

      expect(sent, ['a2']);
      expect(q.isQueued(key: 'a'), isFalse);
    });
  });

  test('waits for a slider drag to settle before writing', () {
    fakeAsync((async) {
      final q = queue();
      for (var i = 0; i < 10; i++) {
        q.enqueue(key: 'a', write: write('a$i'));
        async.elapse(const Duration(milliseconds: 100));
      }
      expect(sent, isEmpty);

      async.elapse(debounce);

      expect(sent, ['a9']);
    });
  });

  test('sends settings in the order they were changed', () {
    fakeAsync((async) {
      queue()
        ..enqueue(key: 'a', write: write('a'))
        ..enqueue(key: 'b', write: write('b'))
        ..enqueue(key: 'c', write: write('c'));
      async.elapse(debounce);

      expect(sent, ['a', 'b', 'c']);
    });
  });

  test('never has two writes on the way at once', () {
    fakeAsync((async) {
      final first = Completer<void>();
      var started = 0;
      queue()
        ..enqueue(
          key: 'a',
          write: () {
            started++;
            return first.future;
          },
        )
        ..enqueue(
          key: 'b',
          write: () async {
            started++;
          },
        );
      async.elapse(debounce);
      expect(started, 1);

      first.complete();
      async.flushMicrotasks();

      expect(started, 2);
    });
  });

  test('writes again a setting changed while its write was on the way', () {
    fakeAsync((async) {
      final first = Completer<void>();
      final q = queue()
        ..enqueue(
          key: 'a',
          write: () => first.future.then((_) => sent.add('1')),
        );
      async.elapse(debounce);

      q.enqueue(key: 'a', write: write('2'));
      first.complete();
      async.elapse(debounce);

      expect(sent, ['1', '2']);
      expect(q.isQueued(key: 'a'), isFalse);
    });
  });

  test('holds writes while the watch is away and sends them on reconnect', () {
    session = FakeWatchSession(ready: false);
    fakeAsync((async) {
      final q = queue()..enqueue(key: 'a', write: write('a'));
      async.elapse(const Duration(minutes: 5));
      expect(sent, isEmpty);
      expect(q.status.pending, {'a'});

      session.setReady(ready: true);
      async.elapse(IWatchWriteBreaker.bootDelay - const Duration(seconds: 1));
      expect(sent, isEmpty);
      async.elapse(const Duration(seconds: 1));

      expect(sent, ['a']);
      expect(q.status.pending, isEmpty);
    });
  });

  test('retries twice, then keeps the write until the user asks', () {
    fakeAsync((async) {
      var attempts = 0;
      final q = queue()
        ..enqueue(
          key: 'a',
          write: () async {
            attempts++;
            throw const UnknownException(debugMessage: 'Watch did not confirm');
          },
        );
      async.elapse(debounce);
      expect(attempts, 1);
      async.elapse(const Duration(seconds: 1));
      expect(attempts, 2);
      async.elapse(const Duration(seconds: 3));
      expect(attempts, 3);

      async.elapse(const Duration(minutes: 1));
      expect(attempts, 3);
      expect(q.status.failed, {'a'});
      expect(q.isQueued(key: 'a'), isTrue);

      session
        ..setReady(ready: false)
        ..setReady(ready: true);
      async.elapse(const Duration(minutes: 1));
      expect(attempts, 3);
      expect(q.status.failed, {'a'});

      q.retryFailed();
      async.flushMicrotasks();
      expect(attempts, 4);
    });
  });

  test('a failed setting does not hold up the next one', () {
    fakeAsync((async) {
      final q = queue()
        ..enqueue(key: 'a', write: () async => throw const UnknownException())
        ..enqueue(key: 'b', write: write('b'));
      async.elapse(const Duration(seconds: 10));

      expect(sent, ['b']);
      expect(q.status.failed, {'a'});
    });
  });

  test('a write the link dropped during is failed, not sent again', () {
    fakeAsync((async) {
      final first = Completer<void>();
      var calls = 0;
      final q = queue()
        ..enqueue(
          key: 'a',
          write: () {
            calls++;
            return first.future;
          },
        );
      async.elapse(debounce);

      session
        ..setReady(ready: false)
        ..setReady(ready: true);
      first.complete();
      async.elapse(const Duration(minutes: 1));

      expect(calls, 1);
      expect(q.status.failed, {'a'});
    });
  });

  test('a new value sends a failed setting again', () {
    fakeAsync((async) {
      final q = queue()
        ..enqueue(key: 'a', write: () async => throw const UnknownException());
      async.elapse(const Duration(seconds: 10));

      q.enqueue(key: 'a', write: write('a2'));
      async.elapse(debounce);

      expect(sent, ['a2']);
      expect(q.status.failed, isEmpty);
    });
  });

  test('reads back again before writing again', () {
    fakeAsync((async) {
      var writes = 0;
      var reads = 0;
      final q = queue()
        ..enqueue(
          key: 'a',
          write: () async {
            writes++;
            throw const UnknownException();
          },
          confirm: () async {
            reads++;
            throw const RequestTimeoutException();
          },
        );
      async.elapse(const Duration(minutes: 1));

      expect(writes, 1);
      expect(reads, 2);
      expect(q.status.failed, {'a'});
    });
  });

  test('a late read-back that matches counts as sent', () {
    fakeAsync((async) {
      var writes = 0;
      final q = queue()
        ..enqueue(
          key: 'a',
          write: () async {
            writes++;
            throw const RequestTimeoutException();
          },
          confirm: () async => true,
        );
      async.elapse(const Duration(minutes: 1));

      expect(writes, 1);
      expect(q.isQueued(key: 'a'), isFalse);
    });
  });

  test('reports the status, starting with the current one', () {
    fakeAsync((async) {
      final pending = <int>[];
      queue()
        ..enqueue(key: 'a', write: write('a'))
        ..statuses.listen((status) => pending.add(status.pending.length));
      async
        ..flushMicrotasks()
        ..elapse(debounce);

      expect(pending, [1, 0]);
    });
  });
}
