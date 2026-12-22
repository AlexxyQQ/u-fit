import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/core/error/app_exception.dart';
import 'package:ultima_companion/core/error/failure.dart';
import 'package:ultima_companion/core/services/watch_link/data/watch_write_breaker_impl.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/watch_alarm.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/watch_option.dart';
import 'package:ultima_companion/core/services/watch_link/domain/watch_settings_protocol.dart';
import 'package:ultima_companion/features/health/domain/entities/health_day.dart';
import 'package:ultima_companion/features/health/domain/repositories/health_repository.dart';
import 'package:ultima_companion/features/watch_settings/data/repositories/watch_settings_repository_impl.dart';
import 'package:ultima_companion/features/watch_settings/data/services/watch_write_queue.dart';

import '../../../helpers/fake_watch_link.dart';
import '../../../helpers/fake_watch_session.dart';
import '../../../helpers/in_memory_preferences_store.dart';

class _Protocol extends Mock implements IWatchSettingsProtocol {}

class _Health extends Fake implements IHealthRepository {
  int syncs = 0;

  @override
  Future<Either<Failure, List<HealthDay>>> sync() async {
    syncs++;
    return const Right([]);
  }
}

/// A watch that holds goals, a step goal and alarms and answers nothing else.
class _Watch extends Fake implements IWatchSettingsProtocol {
  List<int>? goals = [8000, 400, 30];
  int stepGoal = 8000;
  List<WatchAlarm> alarms = [const WatchAlarm(id: 1, hour: 6, minute: 30)];

  void reset() {
    goals = [10000, 300, 30];
    stepGoal = 10000;
    alarms = [];
  }

  @override
  Future<List<int>> readOption({required WatchOption option}) async =>
      option == WatchOption.dailyGoals
      ? goals!
      : throw const RequestTimeoutException();

  @override
  Future<List<int>> writeOption({
    required WatchOption option,
    required List<int> values,
  }) async {
    goals = values;
    return values;
  }

  @override
  Future<int> readStepGoal() async => stepGoal;

  @override
  Future<int> setStepGoal({required int steps}) async => stepGoal = steps;

  @override
  Future<int> readUnits() async => throw const RequestTimeoutException();

  @override
  Future<int> readTimeFormat() async => throw const RequestTimeoutException();

  @override
  Future<({int current, Set<int> supported})> readLanguage() async =>
      throw const RequestTimeoutException();

  @override
  Future<int> readDisplayTime() async => throw const RequestTimeoutException();

  @override
  Future<List<WatchAlarm>> readAlarms() async => alarms;

  @override
  Future<List<WatchAlarm>> saveAlarm({required WatchAlarm alarm}) async =>
      alarms = [...alarms, alarm];
}

WatchSettingsRepositoryImpl _repository({
  required IWatchSettingsProtocol protocol,
  required FakeWatchSession session,
  InMemoryPreferencesStore? store,
  _Health? health,
}) => WatchSettingsRepositoryImpl(
  protocol: protocol,
  health: health ?? _Health(),
  store: store ?? InMemoryPreferencesStore(),
  writeQueue: WatchWriteQueue(
    session: session,
    breaker: WatchWriteBreakerImpl(
      transport: FakeWatchLink(session: session),
      preferences: store ?? InMemoryPreferencesStore(),
    ),
    debounce: Duration.zero,
    retryDelays: const [],
    bootDelay: Duration.zero,
  ),
);

/// Lets the queue send what it holds.
Future<void> _flush() => Future<void>.delayed(const Duration(milliseconds: 5));

void main() {
  test('keeps the profile on the phone when the watch is away', () async {
    final protocol = _Protocol();
    when(
      () => protocol.writeOption(
        option: WatchOption.profile,
        values: [180, 80, 40, 1],
      ),
    ).thenThrow(Exception('not connected'));
    final repository = _repository(
      protocol: protocol,
      session: FakeWatchSession(ready: false),
    );

    final written = await repository.setOption(
      option: WatchOption.profile,
      values: [180, 80, 40, 1],
    );
    final read = await repository.readOption(option: WatchOption.profile);

    expect(written.getRight().toNullable(), [180, 80, 40, 1]);
    expect(read.getRight().toNullable(), [180, 80, 40, 1]);
    verifyNever(
      () => protocol.writeOption(
        option: WatchOption.profile,
        values: [180, 80, 40, 1],
      ),
    );
  });

  test('notices a reset and sends the saved settings back', () async {
    final watch = _Watch();
    final repository = _repository(
      protocol: watch,
      session: FakeWatchSession(),
    );

    expect((await repository.checkSavedSettings()).getRight().toNullable(), 0);
    watch.reset();
    expect((await repository.checkSavedSettings()).getRight().toNullable(), 3);

    final restored = (await repository.restoreSavedSettings())
        .getRight()
        .toNullable();
    expect(restored, (sent: 3, failed: 0));
    expect(watch.goals, [8000, 400, 30]);
    expect(watch.stepGoal, 8000);
    expect(watch.alarms, [const WatchAlarm(id: 1, hour: 6, minute: 30)]);
    expect((await repository.checkSavedSettings()).getRight().toNullable(), 0);
  });

  test('a change made through the app becomes the saved value', () async {
    final watch = _Watch();
    final repository = _repository(
      protocol: watch,
      session: FakeWatchSession(),
    );
    await repository.checkSavedSettings();
    await repository.setStepGoal(steps: 12000);
    await _flush();
    watch.reset();

    await repository.restoreSavedSettings();

    expect(watch.stepGoal, 12000);
  });

  test('keeping the watch settings stops the difference', () async {
    final watch = _Watch();
    final repository = _repository(
      protocol: watch,
      session: FakeWatchSession(),
    );
    await repository.checkSavedSettings();
    watch.reset();
    await repository.keepWatchSettings();

    expect((await repository.checkSavedSettings()).getRight().toNullable(), 0);
  });

  test('a change still waiting for the watch is saved at once', () async {
    final watch = _Watch();
    final session = FakeWatchSession(ready: false);
    final repository = _repository(protocol: watch, session: session);
    await repository.checkSavedSettings();

    final result = await repository.setStepGoal(steps: 12000);

    expect(result.getRight().toNullable(), 12000);
    expect(watch.stepGoal, 8000);

    // Neither a check nor keeping the watch's values may undo the change.
    expect((await repository.checkSavedSettings()).getRight().toNullable(), 0);
    await repository.keepWatchSettings();

    session.setReady(ready: true);
    await _flush();
    expect(watch.stepGoal, 12000);

    watch.reset();
    await repository.restoreSavedSettings();
    expect(watch.stepGoal, 12000);
  });

  test('an alarm changed offline is kept and sent after reconnect', () async {
    final watch = _Watch();
    final session = FakeWatchSession(ready: false);
    final repository = _repository(protocol: watch, session: session);
    await repository.checkSavedSettings();
    const alarm = WatchAlarm(id: 2, hour: 7, minute: 15);

    await repository.saveAlarm(alarm: alarm);

    // The unsent alarm is not taken for one the watch lost.
    expect((await repository.checkSavedSettings()).getRight().toNullable(), 0);
    session.setReady(ready: true);
    await _flush();
    expect(watch.alarms, contains(alarm));
  });

  test('syncStatus lists what is waiting for the watch', () async {
    final repository = _repository(
      protocol: _Watch(),
      session: FakeWatchSession(ready: false),
    );
    await repository.setStepGoal(steps: 12000);

    final status = await repository.syncStatus.first;

    expect(status.pending, {'stepGoal'});
  });

  group('automatic heart rate interval', () {
    const key = 'o.heartRateInterval';

    test('an old saved 60 minute code is saved as 30 minutes', () async {
      final store = InMemoryPreferencesStore();
      await store.setString(
        key: WatchSettingsRepositoryImpl.snapshotKey,
        value: '{"items":{"$key":[12]},"alarms":null}',
      );
      final repository = _repository(
        protocol: _Watch(),
        session: FakeWatchSession(),
        store: store,
      );

      await repository.setStepGoal(steps: 9000);

      expect(
        store.getString(key: WatchSettingsRepositoryImpl.snapshotKey),
        contains('"$key":[6]'),
      );
    });

    test(
      'switches off a code the watch reports that it does not keep',
      () async {
        final protocol = _Protocol();
        when(
          () => protocol.readOption(option: WatchOption.heartRateInterval),
        ).thenAnswer((_) async => [12]);
        when(
          () => protocol.writeOption(
            option: WatchOption.heartRateInterval,
            values: [0],
          ),
        ).thenAnswer((_) async => [0]);
        final repository = _repository(
          protocol: protocol,
          session: FakeWatchSession(),
        );

        final read = await repository.readOption(
          option: WatchOption.heartRateInterval,
        );
        await _flush();

        expect(read.getRight().toNullable(), [0]);
        verify(
          () => protocol.writeOption(
            option: WatchOption.heartRateInterval,
            values: [0],
          ),
        ).called(1);
      },
    );

    test('pulls the readings once measuring is on, not when off', () async {
      final protocol = _Protocol();
      when(
        () => protocol.writeOption(
          option: WatchOption.heartRateInterval,
          values: any(named: 'values'),
        ),
      ).thenAnswer((invocation) async => [2]);
      final health = _Health();
      final repository = _repository(
        protocol: protocol,
        session: FakeWatchSession(),
        health: health,
      );

      await repository.setOption(
        option: WatchOption.heartRateInterval,
        values: [0],
      );
      await _flush();
      expect(health.syncs, 0);
      await repository.setOption(
        option: WatchOption.heartRateInterval,
        values: [2],
      );
      await _flush();

      expect(health.syncs, 1);
    });
  });
}
