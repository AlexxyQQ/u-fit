import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/services/phone_capture/domain/entities/captured_notification.dart';
import '../../../../core/services/phone_capture/domain/entities/phone_call.dart';
import '../../../../core/services/phone_capture/domain/enums/call_state.dart';
import '../../../../core/services/watch_link/domain/entities/watch_protocol_event.dart';
import '../../../../core/services/watch_link/domain/entities/watch_session_state.dart';
import '../../../phone_events/domain/enums/delivery_status.dart';
import '../../../phone_events/domain/usecases/dismiss_watch_call_use_case.dart';
import '../../../phone_events/domain/usecases/forward_incoming_call_use_case.dart';
import '../../../phone_events/domain/usecases/forward_missed_call_use_case.dart';
import '../../../phone_events/domain/usecases/forward_notification_use_case.dart';
import '../../../phone_events/domain/usecases/observe_watch_events_use_case.dart';
import '../../../watch_connection/domain/usecases/observe_watch_session_use_case.dart';
import '../../domain/enums/test_app_kind.dart';
import '../../domain/usecases/send_raw_frame_use_case.dart';
import '../enums/watch_test_outcome.dart';

part 'watch_test_event.dart';
part 'watch_test_state.dart';

@injectable
class WatchTestBloc extends Bloc<WatchTestEvent, WatchTestState> {
  WatchTestBloc({
    required ObserveWatchSessionUseCase observeSession,
    required ObserveWatchEventsUseCase observeWatchEvents,
    required ForwardNotificationUseCase forwardNotification,
    required ForwardIncomingCallUseCase forwardCall,
    required ForwardMissedCallUseCase forwardMissedCall,
    required DismissWatchCallUseCase dismissWatchCall,
    required SendRawFrameUseCase sendRawFrame,
  }) : _observeSession = observeSession,
       _observeWatchEvents = observeWatchEvents,
       _forwardNotification = forwardNotification,
       _forwardCall = forwardCall,
       _forwardMissedCall = forwardMissedCall,
       _dismissWatchCall = dismissWatchCall,
       _sendRawFrame = sendRawFrame,
       super(const WatchTestState()) {
    on<WatchTestStarted>(_onStarted, transformer: restartable());
    on<WatchTestAppChanged>(
      (event, emit) => emit(state.copyWith(app: event.app)),
    );
    on<WatchTestSendEvent>(_onSend, transformer: sequential());
  }

  final ObserveWatchSessionUseCase _observeSession;
  final ObserveWatchEventsUseCase _observeWatchEvents;
  final ForwardNotificationUseCase _forwardNotification;
  final ForwardIncomingCallUseCase _forwardCall;
  final ForwardMissedCallUseCase _forwardMissedCall;
  final DismissWatchCallUseCase _dismissWatchCall;
  final SendRawFrameUseCase _sendRawFrame;

  StreamSubscription<WatchProtocolEvent>? _watchEvents;

  @override
  Future<void> close() async {
    await _watchEvents?.cancel();
    return super.close();
  }

  Future<void> _onStarted(
    WatchTestStarted event,
    Emitter<WatchTestState> emit,
  ) async {
    _watchEvents ??= _observeWatchEvents().listen((watchEvent) {
      if (watchEvent is WatchRejectCallRequested) {
        add(const _WatchTestRejected());
      }
    }, onError: addError);
    await emit.forEach<WatchSessionState>(
      _observeSession(),
      onData: (session) => state.copyWith(
        session: session,
        isRinging: session.phase.isReady && state.isRinging,
      ),
    );
  }

  Future<void> _onSend(
    WatchTestSendEvent event,
    Emitter<WatchTestState> emit,
  ) async {
    if (event is _WatchTestRejected && !state.isRinging) {
      return;
    }
    emit(state.copyWith(isSending: true));
    switch (event) {
      case WatchTestNotificationRequested(:final title, :final body):
        final entry = await _forwardNotification(
          notification: CapturedNotification(
            packageName: state.app.packageName,
            appName: state.app.appName,
            title: title,
            text: body,
            postedAt: DateTime.now(),
            isSmsApp: state.app.isSmsApp,
          ),
          duringCall: false,
        );
        emit(
          state.finished(
            result: _outcome(
              delivery: entry.delivery,
              sent: WatchTestOutcome.notificationSent,
            ),
          ),
        );
      case WatchTestCallRequested(:final name, :final number):
        final entry = await _forwardCall(
          incoming: _call(state: CallState.ringing, name: name, number: number),
        );
        emit(
          state.finished(
            result: _outcome(
              delivery: entry.delivery,
              sent: WatchTestOutcome.callShown,
            ),
            isRinging: entry.delivery == DeliveryStatus.forwarded,
          ),
        );
      case WatchTestCallEndRequested():
        final result = await _dismissWatchCall();
        emit(
          state.finished(
            result: result.isRight()
                ? WatchTestOutcome.callEnded
                : WatchTestOutcome.failed,
            isRinging: false,
          ),
        );
      case WatchTestMissedCallRequested(:final name, :final number):
        if (state.isRinging) {
          await _dismissWatchCall();
        }
        final entry = await _forwardMissedCall(
          missed: _call(state: CallState.idle, name: name, number: number),
        );
        emit(
          state.finished(
            result: _outcome(
              delivery: entry.delivery,
              sent: WatchTestOutcome.missedCallSent,
            ),
            isRinging: false,
          ),
        );
      case WatchTestRawFrameRequested(:final hex):
        final result = await _sendRawFrame(hex: hex);
        emit(
          state.finished(
            result: result.isRight()
                ? WatchTestOutcome.rawFrameSent
                : WatchTestOutcome.failed,
          ),
        );
      case _WatchTestRejected():
        await _dismissWatchCall();
        emit(
          state.finished(
            result: WatchTestOutcome.rejectedByWatch,
            isRinging: false,
          ),
        );
    }
  }

  PhoneCall _call({
    required CallState state,
    required String name,
    required String number,
  }) => PhoneCall(
    state: state,
    at: DateTime.now(),
    number: number.trim().isEmpty ? null : number.trim(),
    contactName: name.trim().isEmpty ? null : name.trim(),
  );

  WatchTestOutcome _outcome({
    required DeliveryStatus delivery,
    required WatchTestOutcome sent,
  }) => switch (delivery) {
    DeliveryStatus.forwarded => sent,
    DeliveryStatus.skipped => WatchTestOutcome.skipped,
    DeliveryStatus.failed => WatchTestOutcome.failed,
  };
}
