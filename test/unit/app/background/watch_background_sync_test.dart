import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/app/background/watch_background_sync.dart';
import 'package:ultima_companion/core/error/failure.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/watch_session_state.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/watch_session_phase.dart';
import 'package:ultima_companion/core/services/watch_link/domain/watch_write_breaker.dart';
import 'package:ultima_companion/features/health/domain/entities/health_day.dart';
import 'package:ultima_companion/features/health/domain/usecases/observe_health_history_use_case.dart';
import 'package:ultima_companion/features/health/domain/usecases/sync_health_history_use_case.dart';
import 'package:ultima_companion/features/watch_connection/domain/usecases/observe_watch_session_use_case.dart';

class _Session extends Mock implements ObserveWatchSessionUseCase {}

class _Sync extends Mock implements SyncHealthHistoryUseCase {}

class _Observe extends Mock implements ObserveHealthHistoryUseCase {}

void main() {
  const ready = WatchSessionState(phase: WatchSessionPhase.ready);
  const away = WatchSessionState();
  const boot = IWatchWriteBreaker.bootDelay;

  late _Sync sync;
  // ignore: close_sinks
  late StreamController<WatchSessionState> session;
  // ignore: close_sinks
  late StreamController<List<HealthDay>> history;
  late WatchBackgroundSync service;
  late FakeAsync clock;

  void run(void Function() body) {
    fakeAsync((async) {
      clock = async;
      session = StreamController<WatchSessionState>.broadcast();
      history = StreamController<List<HealthDay>>.broadcast();
      final observeSession = _Session();
      final observeHistory = _Observe();
      sync = _Sync();
      when(observeSession.call).thenAnswer((_) => session.stream);
      when(observeHistory.call).thenAnswer((_) => history.stream);
      when(sync.call).thenAnswer((_) async => const Right(<HealthDay>[]));
      service = WatchBackgroundSync(
        observeSession: observeSession,
        syncHistory: sync,
        observeHistory: observeHistory,
        clock: () => async.getClock(DateTime(2026)).now(),
      )..start();
      body();
      unawaited(service.dispose());
      async.flushMicrotasks();
    });
  }

  void emit(WatchSessionState state) {
    session.add(state);
    clock.flushMicrotasks();
  }

  test('syncs once the watch is ready and settled, not before', () {
    run(() {
      emit(ready);
      clock.elapse(boot - const Duration(seconds: 1));
      verifyNever(sync.call);

      clock.elapse(const Duration(seconds: 1));

      verify(sync.call).called(1);
    });
  });

  test('syncs every 15 minutes while the watch stays ready', () {
    run(() {
      emit(ready);
      clock
        ..elapse(boot)
        ..elapse(WatchBackgroundSync.interval);

      verify(sync.call).called(2);
    });
  });

  test('a later session event syncs when one is overdue, as on iOS', () {
    run(() {
      emit(ready);
      clock
        ..elapse(boot)
        ..elapse(WatchBackgroundSync.interval - const Duration(minutes: 1));
      emit(ready.copyWith(battery: 80));
      verify(sync.call).called(1);

      clock.elapse(const Duration(minutes: 2));
      emit(ready.copyWith(battery: 79));

      verify(sync.call).called(1);
    });
  });

  test('a reconnect right after a sync does not read the watch again', () {
    run(() {
      emit(ready);
      clock.elapse(boot);
      emit(away);
      clock.elapse(const Duration(minutes: 1));
      emit(ready);
      clock.elapse(boot);

      verify(sync.call).called(1);
    });
  });

  test('a sync another screen already made counts', () {
    run(() {
      history.add(const []);
      clock.flushMicrotasks();
      emit(ready);
      clock.elapse(boot);

      verifyNever(sync.call);
    });
  });

  test('stops when the watch goes away', () {
    run(() {
      emit(ready);
      emit(away);
      clock.elapse(WatchBackgroundSync.interval * 2);

      verifyNever(sync.call);
    });
  });

  test('retries a failed sync sooner than the next interval', () {
    run(() {
      when(sync.call).thenAnswer((_) async => const Left(Failure.unknown()));
      emit(ready);
      clock.elapse(boot);
      verify(sync.call).called(1);

      when(sync.call).thenAnswer((_) async => const Right(<HealthDay>[]));
      clock.elapse(WatchBackgroundSync.retryAfter);

      verify(sync.call).called(1);
    });
  });

  test('never runs two syncs at once', () {
    run(() {
      final pending = Completer<Either<Failure, List<HealthDay>>>();
      when(sync.call).thenAnswer((_) => pending.future);
      emit(ready);
      clock.elapse(boot);
      emit(ready.copyWith(battery: 70));
      emit(ready.copyWith(battery: 60));

      verify(sync.call).called(1);
      pending.complete(const Right(<HealthDay>[]));
    });
  });
}
