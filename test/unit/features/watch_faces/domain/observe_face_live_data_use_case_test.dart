import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rxdart/rxdart.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/watch_session_state.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/watch_session_phase.dart';
import 'package:ultima_companion/features/health/domain/entities/health_day.dart';
import 'package:ultima_companion/features/health/domain/usecases/get_health_history_use_case.dart';
import 'package:ultima_companion/features/health/domain/usecases/observe_health_history_use_case.dart';
import 'package:ultima_companion/features/watch_connection/domain/usecases/observe_watch_session_use_case.dart';
import 'package:ultima_companion/features/watch_faces/domain/entities/face_live_data.dart';
import 'package:ultima_companion/features/watch_faces/domain/usecases/observe_face_live_data_use_case.dart';

class _Get extends Mock implements GetHealthHistoryUseCase {}

class _Observe extends Mock implements ObserveHealthHistoryUseCase {}

class _Session extends Mock implements ObserveWatchSessionUseCase {}

void main() {
  late StreamController<List<HealthDay>> changes;
  late StreamController<WatchSessionState> session;
  late List<HealthDay> saved;
  late ObserveFaceLiveDataUseCase useCase;

  setUp(() {
    changes = StreamController<List<HealthDay>>.broadcast(sync: true);
    session = StreamController<WatchSessionState>.broadcast(sync: true);
    saved = const [];
    final get = _Get();
    final observe = _Observe();
    final watch = _Session();
    when(() => get()).thenAnswer((_) => saved);
    when(() => observe()).thenAnswer((_) => changes.stream);
    when(
      () => watch(),
    ).thenAnswer((_) => session.stream.startWith(const WatchSessionState()));
    useCase = ObserveFaceLiveDataUseCase(
      getHistory: get,
      observeHistory: observe,
      observeSession: watch,
    );
  });

  tearDown(() async {
    await changes.close();
    await session.close();
  });

  HealthDay today({int? steps, int? heart, int? calories, int? meters}) {
    final now = DateTime.now();
    return HealthDay(
      date: DateTime(now.year, now.month, now.day),
      steps: steps,
      heartAverage: heart,
      calories: calories,
      distanceMeters: meters,
    );
  }

  test('falls back to the sample until the watch has reported', () {
    fakeAsync((async) {
      final seen = <FaceLiveData>[];
      final sub = useCase().listen(seen.add);
      async.flushMicrotasks();

      final first = seen.first;
      expect(first.steps, FaceLiveData.sample.steps);
      expect(first.heartRate, FaceLiveData.sample.heartRate);
      expect(first.battery, FaceLiveData.sample.battery);
      unawaited(sub.cancel());
    });
  });

  test('uses today synced numbers and the ready watch battery', () {
    fakeAsync((async) {
      saved = [today(steps: 123, heart: 61, calories: 42, meters: 2500)];
      final seen = <FaceLiveData>[];
      final sub = useCase().listen(seen.add);
      session.add(
        const WatchSessionState(phase: WatchSessionPhase.ready, battery: 55),
      );
      async.flushMicrotasks();

      expect(seen.last.steps, 123);
      expect(seen.last.heartRate, 61);
      expect(seen.last.calories, 42);
      expect(seen.last.distanceKm, 2.5);
      expect(seen.last.battery, 55);
      unawaited(sub.cancel());
    });
  });

  test('propagates a sync and ignores battery while not ready', () {
    fakeAsync((async) {
      final seen = <FaceLiveData>[];
      final sub = useCase().listen(seen.add);
      session.add(const WatchSessionState(battery: 9));
      changes.add([today(steps: 999)]);
      async.flushMicrotasks();

      expect(seen.last.steps, 999);
      expect(seen.last.battery, FaceLiveData.sample.battery);
      unawaited(sub.cancel());
    });
  });

  test('ticks the clock once a second and stops when cancelled', () {
    fakeAsync((async) {
      final seen = <FaceLiveData>[];
      final sub = useCase().listen(seen.add);
      async.elapse(const Duration(seconds: 3));
      final ticks = seen.length;

      expect(ticks, 4);
      unawaited(sub.cancel());
      async.elapse(const Duration(seconds: 5));
      expect(seen.length, ticks);
      expect(async.pendingTimers, isEmpty);
    });
  });
}
