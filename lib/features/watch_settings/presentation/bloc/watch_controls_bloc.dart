import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/typedef.dart';
import '../../../../core/services/watch_link/domain/entities/watch_alarm.dart';
import '../../../../core/services/watch_link/domain/entities/watch_contact.dart';
import '../../../../core/services/watch_link/domain/entities/watch_session_state.dart';
import '../../../../core/services/watch_link/domain/enums/watch_option.dart';
import '../../../watch_connection/domain/usecases/observe_watch_session_use_case.dart';
import '../../domain/entities/watch_sync_status.dart';
import '../../domain/usecases/delete_alarm_use_case.dart';
import '../../domain/usecases/delete_contact_use_case.dart';
import '../../domain/usecases/find_watch_use_case.dart';
import '../../domain/usecases/observe_watch_sync_use_case.dart';
import '../../domain/usecases/read_alarms_use_case.dart';
import '../../domain/usecases/read_contacts_use_case.dart';
import '../../domain/usecases/read_watch_option_use_case.dart';
import '../../domain/usecases/retry_watch_writes_use_case.dart';
import '../../domain/usecases/save_alarm_use_case.dart';
import '../../domain/usecases/save_contact_use_case.dart';
import '../../domain/usecases/set_watch_option_use_case.dart';

part 'watch_controls_event.dart';
part 'watch_controls_state.dart';

@injectable
class WatchControlsBloc extends Bloc<WatchControlsEvent, WatchControlsState> {
  WatchControlsBloc({
    required ObserveWatchSessionUseCase observeSession,
    required ObserveWatchSyncUseCase observeSync,
    required RetryWatchWritesUseCase retry,
    required ReadWatchOptionUseCase readOption,
    required SetWatchOptionUseCase setOption,
    required ReadAlarmsUseCase readAlarms,
    required SaveAlarmUseCase saveAlarm,
    required DeleteAlarmUseCase deleteAlarm,
    required ReadContactsUseCase readContacts,
    required SaveContactUseCase saveContact,
    required DeleteContactUseCase deleteContact,
    required FindWatchUseCase findWatch,
  }) : _observeSession = observeSession,
       _observeSync = observeSync,
       _retry = retry,
       _readOption = readOption,
       _setOption = setOption,
       _readAlarms = readAlarms,
       _saveAlarm = saveAlarm,
       _deleteAlarm = deleteAlarm,
       _readContacts = readContacts,
       _saveContact = saveContact,
       _deleteContact = deleteContact,
       _findWatch = findWatch,
       super(const WatchControlsState()) {
    on<WatchControlsRetried>(_onRetried, transformer: droppable());
    on<WatchControlsStarted>(_onStarted, transformer: restartable());
    on<WatchControlsRefreshed>(_onRefreshed, transformer: restartable());
    // Concurrent so each change shows at once; saving them is ordered below.
    on<WatchControlsAction>(_onAction, transformer: concurrent());
    on<WatchControlsFindRequested>(_onFind, transformer: droppable());
  }

  final ObserveWatchSessionUseCase _observeSession;
  final ObserveWatchSyncUseCase _observeSync;
  final RetryWatchWritesUseCase _retry;
  final ReadWatchOptionUseCase _readOption;
  final SetWatchOptionUseCase _setOption;
  final ReadAlarmsUseCase _readAlarms;
  final SaveAlarmUseCase _saveAlarm;
  final DeleteAlarmUseCase _deleteAlarm;
  final ReadContactsUseCase _readContacts;
  final SaveContactUseCase _saveContact;
  final DeleteContactUseCase _deleteContact;
  final FindWatchUseCase _findWatch;

  int _generation = 0;
  Future<void> _saving = Future<void>.value();

  /// Settings with a write on its way to the watch.
  Set<String> _queued = const {};

  /// Settings the user changed since the last refresh began.
  final Set<String> _changed = {};

  Future<void> _onStarted(
    WatchControlsStarted event,
    Emitter<WatchControlsState> emit,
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
          add(const WatchControlsRefreshed());
        }
        return state.copyWith(ready: ready);
      },
    ),
    emit.forEach<WatchSyncStatus>(
      _observeSync(),
      onData: (status) {
        _queued = status.queued;
        final own = status.only(test: (key) => !WatchSettingKey.isGeneral(key));
        return state.copyWith(
          pendingCount: own.pending.length,
          failedKeys: own.failed,
        );
      },
    ),
  ]);

  Future<void> _onAction(
    WatchControlsAction event,
    Emitter<WatchControlsState> emit,
  ) async {
    switch (event) {
      case WatchControlsOptionChanged(:final option, :final values):
        _changed.add(WatchSettingKey.option(option));
        emit(state.withOption(option: option, values: values));
        await _save(
          emit: emit,
          call: () => _setOption(option: option, values: values),
        );
      case WatchControlsAlarmSaved(:final alarm):
        _changed.add(WatchSettingKey.alarm(alarm.id));
        emit(
          state.copyWith(
            alarms: [...?state.alarms?.where((a) => a.id != alarm.id), alarm]
              ..sort((a, b) => a.id.compareTo(b.id)),
          ),
        );
        await _save(
          emit: emit,
          call: () => _saveAlarm(alarm: alarm),
        );
      case WatchControlsAlarmDeleted(:final id):
        _changed.add(WatchSettingKey.alarm(id));
        emit(
          state.copyWith(alarms: [...?state.alarms?.where((a) => a.id != id)]),
        );
        await _save(
          emit: emit,
          call: () => _deleteAlarm(id: id),
        );
      case WatchControlsContactSaved(:final contact):
        emit(
          state.copyWith(
            contacts: [
              ...state.contacts.where((c) => c.id != contact.id),
              contact,
            ]..sort((a, b) => a.id.compareTo(b.id)),
          ),
        );
        await _save(
          emit: emit,
          call: () => _saveContact(contact: contact),
        );
      case WatchControlsContactDeleted(:final id):
        emit(
          state.copyWith(
            contacts: [...state.contacts.where((c) => c.id != id)],
          ),
        );
        await _save(
          emit: emit,
          call: () => _deleteContact(id: id),
        );
    }
  }

  Future<void> _onFind(
    WatchControlsFindRequested event,
    Emitter<WatchControlsState> emit,
  ) async {
    if (!state.ready) {
      return;
    }
    final result = await _findWatch();
    if (!emit.isDone && result.isLeft()) {
      emit(state.copyWith(failed: true));
    }
  }

  Future<void> _onRetried(
    WatchControlsRetried event,
    Emitter<WatchControlsState> emit,
  ) async {
    final result = await _retry();
    if (!emit.isDone && result.isLeft()) {
      emit(state.copyWith(failed: true));
    }
  }

  // Settings that fail to load stay hidden rather than showing a guess.
  Future<void> _onRefreshed(
    WatchControlsRefreshed event,
    Emitter<WatchControlsState> emit,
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
      call: _readContacts(),
      onValue: (contacts) => state.copyWith(contacts: contacts),
    );
    await _read(
      emit: emit,
      generation: generation,
      call: _readAlarms(),
      onValue: (watch) {
        bool held(WatchAlarm a) => _holds(WatchSettingKey.alarm(a.id));
        return state.copyWith(
          alarms: [
            ...watch.where((a) => !held(a)),
            ...?state.alarms?.where(held),
          ]..sort((a, b) => a.id.compareTo(b.id)),
        );
      },
    );
    for (final option in WatchOption.values) {
      final key = WatchSettingKey.option(option);
      if (!state.ready || _holds(key)) {
        continue;
      }
      await _read(
        emit: emit,
        generation: generation,
        call: _readOption(option: option),
        onValue: (values) => _holds(key)
            ? state
            : state.withOption(option: option, values: values),
      );
    }
  }

  Future<void> _read<T>({
    required Emitter<WatchControlsState> emit,
    required int generation,
    required ResultFuture<T> call,
    required WatchControlsState Function(T value) onValue,
  }) async {
    final result = await call;
    // A reply that arrives after a disconnect belongs to no watch.
    if (emit.isDone || !state.ready || generation != _generation) {
      return;
    }
    emit(result.fold((_) => state.copyWith(failed: true), onValue));
  }

  /// Saving goes one at a time so the last change is the one that is kept.
  Future<void> _save({
    required Emitter<WatchControlsState> emit,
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

  /// A value read from the watch is older than what the user asked for.
  bool _holds(String key) => _changed.contains(key) || _queued.contains(key);
}
