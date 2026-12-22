import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/typedef.dart';
import '../../../../core/services/watch_link/domain/entities/watch_session_state.dart';
import '../../../watch_connection/domain/usecases/observe_watch_session_use_case.dart';
import '../../domain/entities/watch_sync_status.dart';
import '../../domain/usecases/observe_watch_sync_use_case.dart';
import '../../domain/usecases/read_display_time_use_case.dart';
import '../../domain/usecases/read_step_goal_use_case.dart';
import '../../domain/usecases/read_time_format_use_case.dart';
import '../../domain/usecases/read_watch_language_use_case.dart';
import '../../domain/usecases/read_watch_units_use_case.dart';
import '../../domain/usecases/retry_watch_writes_use_case.dart';
import '../../domain/usecases/set_display_time_use_case.dart';
import '../../domain/usecases/set_step_goal_use_case.dart';
import '../../domain/usecases/set_time_format_use_case.dart';
import '../../domain/usecases/set_watch_language_use_case.dart';
import '../../domain/usecases/set_watch_units_use_case.dart';

part 'watch_settings_event.dart';
part 'watch_settings_state.dart';

@injectable
class WatchSettingsBloc extends Bloc<WatchSettingsEvent, WatchSettingsState> {
  WatchSettingsBloc({
    required ObserveWatchSessionUseCase observeSession,
    required ObserveWatchSyncUseCase observeSync,
    required RetryWatchWritesUseCase retry,
    required ReadStepGoalUseCase readGoal,
    required SetStepGoalUseCase setGoal,
    required ReadWatchLanguageUseCase readLanguage,
    required SetWatchLanguageUseCase setLanguage,
    required ReadDisplayTimeUseCase readDisplayTime,
    required SetDisplayTimeUseCase setDisplayTime,
    required ReadTimeFormatUseCase readTimeFormat,
    required SetTimeFormatUseCase setTimeFormat,
    required ReadWatchUnitsUseCase readUnits,
    required SetWatchUnitsUseCase setUnits,
  }) : _observeSession = observeSession,
       _observeSync = observeSync,
       _retry = retry,
       _readGoal = readGoal,
       _setGoal = setGoal,
       _readLanguage = readLanguage,
       _setLanguage = setLanguage,
       _readDisplayTime = readDisplayTime,
       _setDisplayTime = setDisplayTime,
       _readTimeFormat = readTimeFormat,
       _setTimeFormat = setTimeFormat,
       _readUnits = readUnits,
       _setUnits = setUnits,
       super(const WatchSettingsState()) {
    on<WatchSettingsRetried>(_retried, transformer: droppable());
    on<WatchSettingsStarted>(_started, transformer: restartable());
    on<WatchSettingsRefresh>(_refresh, transformer: restartable());
    // Concurrent so each change shows at once; saving them is ordered below.
    on<WatchSettingsAction>(_action, transformer: concurrent());
  }
  final ObserveWatchSessionUseCase _observeSession;
  final ObserveWatchSyncUseCase _observeSync;
  final RetryWatchWritesUseCase _retry;
  final ReadStepGoalUseCase _readGoal;
  final SetStepGoalUseCase _setGoal;
  final ReadWatchLanguageUseCase _readLanguage;
  final SetWatchLanguageUseCase _setLanguage;
  final ReadDisplayTimeUseCase _readDisplayTime;
  final SetDisplayTimeUseCase _setDisplayTime;
  final ReadTimeFormatUseCase _readTimeFormat;
  final SetTimeFormatUseCase _setTimeFormat;
  final ReadWatchUnitsUseCase _readUnits;
  final SetWatchUnitsUseCase _setUnits;

  int _generation = 0;
  Future<void> _saving = Future<void>.value();

  /// Settings with a write on its way to the watch.
  Set<String> _queued = const {};

  /// Settings the user changed since the last refresh began.
  final Set<String> _changed = {};

  Future<void> _started(
    WatchSettingsStarted event,
    Emitter<WatchSettingsState> emit,
  ) => Future.wait([
    emit.forEach<WatchSessionState>(
      _observeSession(),
      onData: (session) {
        final ready = session.phase.isReady;
        if (ready == state.ready) {
          return state;
        }
        _generation++;
        if (ready) {
          add(const WatchSettingsRefresh());
        }
        return state.copyWith(ready: ready);
      },
    ),
    emit.forEach<WatchSyncStatus>(
      _observeSync(),
      onData: (status) {
        _queued = status.queued;
        final own = status.only(test: WatchSettingKey.isGeneral);
        return state.copyWith(
          pendingCount: own.pending.length,
          failedKeys: own.failed,
        );
      },
    ),
  ]);

  Future<void> _action(
    WatchSettingsAction event,
    Emitter<WatchSettingsState> emit,
  ) async {
    switch (event) {
      case WatchSettingsGoalChanged(:final steps):
        _changed.add(WatchSettingKey.stepGoal);
        emit(state.copyWith(goal: steps, failed: false));
        await _save(
          emit: emit,
          call: () => _setGoal(steps: steps),
        );
      case WatchSettingsDisplayTimeChanged(:final seconds):
        _changed.add(WatchSettingKey.displayTime);
        emit(state.copyWith(displayTime: seconds, failed: false));
        await _save(
          emit: emit,
          call: () => _setDisplayTime(seconds: seconds),
        );
      case WatchSettingsTimeFormatChanged(:final value):
        _changed.add(WatchSettingKey.timeFormat);
        emit(state.copyWith(timeFormat: value, failed: false));
        await _save(
          emit: emit,
          call: () => _setTimeFormat(value: value),
        );
      case WatchSettingsUnitsChanged(:final value):
        _changed.add(WatchSettingKey.units);
        emit(state.copyWith(units: value, failed: false));
        await _save(
          emit: emit,
          call: () => _setUnits(value: value),
        );
      case WatchSettingsLanguageChanged(:final value):
        _changed.add(WatchSettingKey.language);
        final language = state.language;
        emit(
          state.copyWith(
            failed: false,
            language: language == null
                ? null
                : (current: value, supported: language.supported),
          ),
        );
        await _save(
          emit: emit,
          call: () => _setLanguage(value: value),
        );
    }
  }

  Future<void> _retried(
    WatchSettingsRetried event,
    Emitter<WatchSettingsState> emit,
  ) async {
    final result = await _retry();
    if (!emit.isDone && result.isLeft()) {
      emit(state.copyWith(failed: true));
    }
  }

  // Settings that fail to load stay hidden rather than showing a guess.
  Future<void> _refresh(
    WatchSettingsRefresh event,
    Emitter<WatchSettingsState> emit,
  ) async {
    if (!state.ready) {
      return;
    }
    final generation = _generation;
    _changed.clear();
    emit(state.copyWith(failed: false));
    await _read(
      emit: emit,
      generation: generation,
      key: WatchSettingKey.stepGoal,
      call: _readGoal(),
      onValue: (goal) => state.copyWith(goal: goal),
      onFailure: () => state.copyWith(failed: true),
    );
    await _read(
      emit: emit,
      generation: generation,
      key: WatchSettingKey.language,
      call: _readLanguage(),
      onValue: (language) => state.copyWith(language: language),
    );
    await _read(
      emit: emit,
      generation: generation,
      key: WatchSettingKey.displayTime,
      call: _readDisplayTime(),
      onValue: (seconds) => state.copyWith(displayTime: seconds),
    );
    await _read(
      emit: emit,
      generation: generation,
      key: WatchSettingKey.timeFormat,
      call: _readTimeFormat(),
      onValue: (value) => state.copyWith(timeFormat: value),
    );
    await _read(
      emit: emit,
      generation: generation,
      key: WatchSettingKey.units,
      call: _readUnits(),
      onValue: (value) => state.copyWith(units: value),
    );
  }

  Future<void> _read<T>({
    required Emitter<WatchSettingsState> emit,
    required int generation,
    required String key,
    required ResultFuture<T> call,
    required WatchSettingsState Function(T value) onValue,
    WatchSettingsState Function()? onFailure,
  }) async {
    final result = await call;
    // A reply that arrives after a disconnect belongs to no watch, and one the
    // user has since changed is older than what they asked for.
    if (emit.isDone ||
        !state.ready ||
        generation != _generation ||
        _changed.contains(key) ||
        _queued.contains(key)) {
      return;
    }
    emit(result.fold((_) => onFailure?.call() ?? state, onValue));
  }

  /// Saving goes one at a time so the last change is the one that is kept.
  Future<void> _save({
    required Emitter<WatchSettingsState> emit,
    required ResultFuture<Object?> Function() call,
  }) async {
    final done = _saving.then((_) => call());
    // The next save must run even when this one throws; the caller sees it.
    _saving = done.then((_) {}, onError: (Object _) {});
    final result = await done;
    if (!emit.isDone && result.isLeft()) {
      emit(state.copyWith(failed: true));
    }
  }
}
