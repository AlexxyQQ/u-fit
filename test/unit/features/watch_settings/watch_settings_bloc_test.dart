import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/core/error/failure.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/watch_session_state.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/watch_session_phase.dart';
import 'package:ultima_companion/features/watch_connection/domain/usecases/observe_watch_session_use_case.dart';
import 'package:ultima_companion/features/watch_settings/domain/entities/watch_sync_status.dart';
import 'package:ultima_companion/features/watch_settings/domain/usecases/observe_watch_sync_use_case.dart';
import 'package:ultima_companion/features/watch_settings/domain/usecases/read_display_time_use_case.dart';
import 'package:ultima_companion/features/watch_settings/domain/usecases/read_step_goal_use_case.dart';
import 'package:ultima_companion/features/watch_settings/domain/usecases/read_time_format_use_case.dart';
import 'package:ultima_companion/features/watch_settings/domain/usecases/read_watch_language_use_case.dart';
import 'package:ultima_companion/features/watch_settings/domain/usecases/read_watch_units_use_case.dart';
import 'package:ultima_companion/features/watch_settings/domain/usecases/retry_watch_writes_use_case.dart';
import 'package:ultima_companion/features/watch_settings/domain/usecases/set_display_time_use_case.dart';
import 'package:ultima_companion/features/watch_settings/domain/usecases/set_step_goal_use_case.dart';
import 'package:ultima_companion/features/watch_settings/domain/usecases/set_time_format_use_case.dart';
import 'package:ultima_companion/features/watch_settings/domain/usecases/set_watch_language_use_case.dart';
import 'package:ultima_companion/features/watch_settings/domain/usecases/set_watch_units_use_case.dart';
import 'package:ultima_companion/features/watch_settings/presentation/bloc/watch_settings_bloc.dart';

class _Session extends Mock implements ObserveWatchSessionUseCase {}

class _Sync extends Mock implements ObserveWatchSyncUseCase {}

class _Retry extends Mock implements RetryWatchWritesUseCase {}

class _ReadGoal extends Mock implements ReadStepGoalUseCase {}

class _SetGoal extends Mock implements SetStepGoalUseCase {}

class _ReadLanguage extends Mock implements ReadWatchLanguageUseCase {}

class _SetLanguage extends Mock implements SetWatchLanguageUseCase {}

class _ReadDisplay extends Mock implements ReadDisplayTimeUseCase {}

class _SetDisplay extends Mock implements SetDisplayTimeUseCase {}

class _ReadFormat extends Mock implements ReadTimeFormatUseCase {}

class _SetFormat extends Mock implements SetTimeFormatUseCase {}

class _ReadUnits extends Mock implements ReadWatchUnitsUseCase {}

class _SetUnits extends Mock implements SetWatchUnitsUseCase {}

void main() {
  late StreamController<WatchSessionState> session;
  late StreamController<WatchSyncStatus> sync;
  late _ReadGoal readGoal;
  late _SetGoal setGoal;
  late _ReadLanguage readLanguage;
  late _SetLanguage setLanguage;
  late _SetFormat setFormat;
  late _SetUnits setUnits;
  late WatchSettingsBloc bloc;

  const ready = WatchSessionState(phase: WatchSessionPhase.ready);
  const english = (current: 0, supported: {0, 1});

  setUp(() {
    session = StreamController<WatchSessionState>();
    sync = StreamController<WatchSyncStatus>();
    final observeSession = _Session();
    final observeSync = _Sync();
    when(observeSession.call).thenAnswer((_) => session.stream);
    when(observeSync.call).thenAnswer((_) => sync.stream);
    readGoal = _ReadGoal();
    setGoal = _SetGoal();
    readLanguage = _ReadLanguage();
    setLanguage = _SetLanguage();
    setFormat = _SetFormat();
    setUnits = _SetUnits();
    when(
      () => setUnits(value: any(named: 'value')),
    ).thenAnswer((_) async => right(0));
    final readDisplay = _ReadDisplay();
    final readFormat = _ReadFormat();
    final readUnits = _ReadUnits();
    when(readGoal.call).thenAnswer((_) async => right(8000));
    when(readLanguage.call).thenAnswer((_) async => right(english));
    when(readDisplay.call).thenAnswer((_) async => right(10));
    when(readFormat.call).thenAnswer((_) async => right(1));
    when(readUnits.call).thenAnswer((_) async => right(0));
    when(
      () => setGoal(steps: any(named: 'steps')),
    ).thenAnswer((_) async => right(0));
    when(
      () => setFormat(value: any(named: 'value')),
    ).thenAnswer((_) async => right(0));
    bloc = WatchSettingsBloc(
      observeSession: observeSession,
      observeSync: observeSync,
      retry: _Retry(),
      readGoal: readGoal,
      setGoal: setGoal,
      readLanguage: readLanguage,
      setLanguage: setLanguage,
      readDisplayTime: readDisplay,
      setDisplayTime: _SetDisplay(),
      readTimeFormat: readFormat,
      setTimeFormat: setFormat,
      readUnits: readUnits,
      setUnits: setUnits,
    )..add(const WatchSettingsStarted());
  });

  tearDown(() async {
    await bloc.close();
    await session.close();
    await sync.close();
  });

  Future<void> connect() async {
    session.add(ready);
    await pumpEventQueue();
  }

  test('reads every setting from the watch when it connects', () async {
    await connect();

    expect(bloc.state.goal, 8000);
    expect(bloc.state.language, english);
    expect(bloc.state.displayTime, 10);
    expect(bloc.state.timeFormat, 1);
    expect(bloc.state.units, 0);
  });

  test('shows a step goal before the save has finished', () async {
    await connect();
    final saved = Completer<Either<Failure, int>>();
    when(() => setGoal(steps: 12000)).thenAnswer((_) => saved.future);

    bloc.add(const WatchSettingsGoalChanged(12000));
    await pumpEventQueue();

    expect(bloc.state.goal, 12000);
    expect(saved.isCompleted, isFalse);
    expect(bloc.state.busy, isFalse);
    saved.complete(right(12000));
  });

  test(
    'shows several changes at once while the first is still saving',
    () async {
      await connect();
      final saved = Completer<Either<Failure, int>>();
      when(() => setFormat(value: 0)).thenAnswer((_) => saved.future);
      when(() => setLanguage(value: 1)).thenAnswer((_) async => right(null));

      bloc
        ..add(const WatchSettingsTimeFormatChanged(0))
        ..add(const WatchSettingsLanguageChanged(value: 1))
        ..add(const WatchSettingsUnitsChanged(1));
      await pumpEventQueue();

      expect(bloc.state.timeFormat, 0);
      expect(bloc.state.language?.current, 1);
      expect(bloc.state.language?.supported, {0, 1});
      expect(bloc.state.units, 1);
      saved.complete(right(0));
    },
  );

  test('a refresh keeps a goal that is still waiting for the watch', () async {
    sync.add(const WatchSyncStatus(pending: {'stepGoal'}));
    await pumpEventQueue();
    await connect();
    bloc.add(const WatchSettingsGoalChanged(12000));
    await pumpEventQueue();

    bloc.add(const WatchSettingsRefresh());
    await pumpEventQueue();

    expect(bloc.state.goal, 12000);
    // Everything else follows the watch.
    expect(bloc.state.timeFormat, 1);
  });

  test('a refresh takes the watch goal when nothing is waiting', () async {
    await connect();
    bloc.add(const WatchSettingsGoalChanged(12000));
    await pumpEventQueue();

    bloc.add(const WatchSettingsRefresh());
    await pumpEventQueue();

    expect(bloc.state.goal, 8000);
  });

  test('reports waiting and failed changes', () async {
    sync.add(
      const WatchSyncStatus(
        pending: {'stepGoal', 'units', 'o.raiseToWake'},
        failed: {'language'},
      ),
    );
    await pumpEventQueue();

    expect(bloc.state.pendingCount, 2);
    expect(bloc.state.failedKeys, {'language'});
  });
}
