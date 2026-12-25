import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart' show IconData;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/services/watch_link/domain/entities/discovered_watch.dart';
import '../../../../core/services/watch_link/domain/entities/watch_link_state.dart';
import '../../../../core/services/watch_link/domain/entities/watch_session_state.dart';
import '../../../../core/services/watch_link/domain/enums/watch_link_status.dart';
import '../../../../core/services/watch_link/domain/enums/watch_session_phase.dart';
import '../../domain/entities/remembered_watch.dart';
import '../../domain/usecases/check_background_run_use_case.dart';
import '../../domain/usecases/connect_watch_use_case.dart';
import '../../domain/usecases/disconnect_watch_use_case.dart';
import '../../domain/usecases/forget_watch_use_case.dart';
import '../../domain/usecases/get_remembered_watch_use_case.dart';
import '../../domain/usecases/observe_watch_link_use_case.dart';
import '../../domain/usecases/observe_watch_session_use_case.dart';
import '../../domain/usecases/reconnect_last_watch_use_case.dart';
import '../../domain/usecases/request_background_run_use_case.dart';
import '../../domain/usecases/scan_for_watches_use_case.dart';
import '../../domain/usecases/stop_watch_scan_use_case.dart';
import '../enums/watch_connection_action.dart';
import '../enums/watch_link_content.dart';
import '../enums/watch_session_content.dart';

part 'watch_connection_event.dart';
part 'watch_connection_state.dart';

@injectable
class WatchConnectionBloc
    extends Bloc<WatchConnectionEvent, WatchConnectionState> {
  WatchConnectionBloc({
    required ScanForWatchesUseCase scan,
    required StopWatchScanUseCase stopScan,
    required ObserveWatchLinkUseCase observeLink,
    required ObserveWatchSessionUseCase observeSession,
    required ConnectWatchUseCase connect,
    required DisconnectWatchUseCase disconnect,
    required ReconnectLastWatchUseCase reconnectLast,
    required ForgetWatchUseCase forget,
    required GetRememberedWatchUseCase remembered,
    required CheckBackgroundRunUseCase checkBackgroundRun,
    required RequestBackgroundRunUseCase requestBackgroundRun,
  }) : _scan = scan,
       _stopScan = stopScan,
       _observeLink = observeLink,
       _observeSession = observeSession,
       _connect = connect,
       _disconnect = disconnect,
       _reconnectLast = reconnectLast,
       _forget = forget,
       _remembered = remembered,
       _checkBackgroundRun = checkBackgroundRun,
       _requestBackgroundRun = requestBackgroundRun,
       super(const WatchConnectionState()) {
    on<WatchConnectionStarted>(_onStarted, transformer: droppable());
    on<WatchScanStarted>(_onScanStarted, transformer: droppable());
    on<WatchScanStopped>(_onScanStopped);
    on<WatchConnectRequested>(_onConnectRequested, transformer: droppable());
    on<WatchDisconnectRequested>(
      _onDisconnectRequested,
      transformer: droppable(),
    );
    on<WatchForgetRequested>(_onForgetRequested, transformer: droppable());
    on<WatchBackgroundChecked>(
      _onBackgroundChecked,
      transformer: restartable(),
    );
    on<WatchBackgroundRequested>(
      _onBackgroundRequested,
      transformer: droppable(),
    );
  }

  final ScanForWatchesUseCase _scan;
  final StopWatchScanUseCase _stopScan;
  final ObserveWatchLinkUseCase _observeLink;
  final ObserveWatchSessionUseCase _observeSession;
  final ConnectWatchUseCase _connect;
  final DisconnectWatchUseCase _disconnect;
  final ReconnectLastWatchUseCase _reconnectLast;
  final ForgetWatchUseCase _forget;
  final GetRememberedWatchUseCase _remembered;
  final CheckBackgroundRunUseCase _checkBackgroundRun;
  final RequestBackgroundRunUseCase _requestBackgroundRun;

  Future<void> _onStarted(
    WatchConnectionStarted event,
    Emitter<WatchConnectionState> emit,
  ) async {
    final following = Future.wait([
      emit.forEach<WatchLinkState>(
        _observeLink(),
        onData: (link) => state.copyWith(link: link),
      ),
      emit.forEach<WatchSessionState>(
        _observeSession(),
        onData: (session) => state.copyWith(session: session),
      ),
    ]);
    await _loadRemembered(emit);
    final result = await _reconnectLast();
    result.fold(
      (failure) => emit(
        state.failed(action: WatchConnectionAction.connect, failure: failure),
      ),
      (_) {},
    );
    await following;
  }

  Future<void> _onScanStarted(
    WatchScanStarted event,
    Emitter<WatchConnectionState> emit,
  ) async {
    emit(state.cleared().copyWith(isScanning: true, watches: const []));
    final result = await _scan();
    await result.fold(
      (failure) async => emit(
        state
            .failed(action: WatchConnectionAction.scan, failure: failure)
            .copyWith(isScanning: false),
      ),
      (scan) async {
        await emit.forEach<List<DiscoveredWatch>>(
          scan,
          onData: (watches) => state.copyWith(watches: watches),
        );
        emit(state.copyWith(isScanning: false));
      },
    );
  }

  Future<void> _onScanStopped(
    WatchScanStopped event,
    Emitter<WatchConnectionState> emit,
  ) async {
    if (!state.isScanning) {
      return;
    }
    final result = await _stopScan();
    result.fold(
      (failure) => emit(
        state.failed(action: WatchConnectionAction.scan, failure: failure),
      ),
      (_) {},
    );
  }

  Future<void> _onConnectRequested(
    WatchConnectRequested event,
    Emitter<WatchConnectionState> emit,
  ) async {
    emit(state.cleared());
    if (state.isScanning) {
      add(const WatchScanStopped());
    }
    final result = await _connect(id: event.id, name: event.name);
    await result.fold(
      (failure) async => emit(
        state.failed(action: WatchConnectionAction.connect, failure: failure),
      ),
      (_) => _loadRemembered(emit),
    );
  }

  Future<void> _onDisconnectRequested(
    WatchDisconnectRequested event,
    Emitter<WatchConnectionState> emit,
  ) async {
    emit(state.cleared());
    final result = await _disconnect();
    await result.fold(
      (failure) async => emit(
        state.failed(
          action: WatchConnectionAction.disconnect,
          failure: failure,
        ),
      ),
      (_) => _loadRemembered(emit),
    );
  }

  Future<void> _onForgetRequested(
    WatchForgetRequested event,
    Emitter<WatchConnectionState> emit,
  ) async {
    emit(state.cleared());
    final result = await _forget();
    result.fold(
      (failure) => emit(
        state.failed(
          action: WatchConnectionAction.disconnect,
          failure: failure,
        ),
      ),
      (_) {},
    );
    await _loadRemembered(emit);
  }

  Future<void> _onBackgroundChecked(
    WatchBackgroundChecked event,
    Emitter<WatchConnectionState> emit,
  ) async {
    final result = await _checkBackgroundRun();
    emit(
      state.copyWith(
        backgroundUnrestricted: result.fold((_) => true, (allowed) => allowed),
      ),
    );
  }

  Future<void> _onBackgroundRequested(
    WatchBackgroundRequested event,
    Emitter<WatchConnectionState> emit,
  ) async {
    await _requestBackgroundRun();
  }

  Future<void> _loadRemembered(Emitter<WatchConnectionState> emit) async {
    final result = await _remembered();
    result.fold(
      (failure) => emit(
        state.failed(action: WatchConnectionAction.connect, failure: failure),
      ),
      (watch) => emit(state.copyWith(remembered: () => watch)),
    );
  }
}
