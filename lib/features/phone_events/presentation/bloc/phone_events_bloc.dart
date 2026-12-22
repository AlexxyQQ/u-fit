import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/presentation/failure_text.dart';
import '../../../../core/services/phone_capture/domain/entities/captured_notification.dart';
import '../../../../core/services/phone_capture/domain/entities/phone_call.dart';
import '../../../../core/services/phone_capture/domain/enums/call_state.dart';
import '../../../../core/services/watch_link/domain/entities/watch_protocol_event.dart';
import '../../domain/entities/forwarding_settings.dart';
import '../../domain/entities/phone_event_entry.dart';
import '../../domain/enums/delivery_status.dart';
import '../../domain/enums/phone_event_kind.dart';
import '../../domain/usecases/answer_caller_name_use_case.dart';
import '../../domain/usecases/dismiss_watch_call_use_case.dart';
import '../../domain/usecases/forward_incoming_call_use_case.dart';
import '../../domain/usecases/forward_missed_call_use_case.dart';
import '../../domain/usecases/forward_notification_use_case.dart';
import '../../domain/usecases/get_forwarding_settings_use_case.dart';
import '../../domain/usecases/has_notification_access_use_case.dart';
import '../../domain/usecases/observe_notifications_use_case.dart';
import '../../domain/usecases/observe_phone_calls_use_case.dart';
import '../../domain/usecases/observe_watch_events_use_case.dart';
import '../../domain/usecases/open_notification_access_use_case.dart';
import '../../domain/usecases/press_media_key_use_case.dart';
import '../../domain/usecases/reject_call_from_watch_use_case.dart';
import '../../domain/usecases/set_forwarding_settings_use_case.dart';

part 'phone_events_event.dart';
part 'phone_events_state.dart';

@injectable
class PhoneEventsBloc extends Bloc<PhoneEventsEvent, PhoneEventsState> {
  PhoneEventsBloc({
    required ObserveNotificationsUseCase observeNotifications,
    required ObservePhoneCallsUseCase observeCalls,
    required ObserveWatchEventsUseCase observeWatchEvents,
    required ForwardNotificationUseCase forwardNotification,
    required ForwardIncomingCallUseCase forwardCall,
    required ForwardMissedCallUseCase forwardMissedCall,
    required AnswerCallerNameUseCase answerCallerName,
    required DismissWatchCallUseCase dismissWatchCall,
    required RejectCallFromWatchUseCase rejectCall,
    required GetForwardingSettingsUseCase getSettings,
    required SetForwardingSettingsUseCase setSettings,
    required HasNotificationAccessUseCase hasAccess,
    required OpenNotificationAccessUseCase openAccess,
    required PressMediaKeyUseCase pressMediaKey,
  }) : _observeNotifications = observeNotifications,
       _observeCalls = observeCalls,
       _observeWatchEvents = observeWatchEvents,
       _forwardNotification = forwardNotification,
       _forwardCall = forwardCall,
       _forwardMissedCall = forwardMissedCall,
       _answerCallerName = answerCallerName,
       _dismissWatchCall = dismissWatchCall,
       _rejectCall = rejectCall,
       _getSettings = getSettings,
       _setSettings = setSettings,
       _hasAccess = hasAccess,
       _openAccess = openAccess,
       _pressMediaKey = pressMediaKey,
       super(const PhoneEventsState()) {
    on<PhoneEventsStarted>(_onStarted, transformer: droppable());
    on<PhoneEventsAccessChecked>(_onAccessChecked, transformer: restartable());
    on<PhoneEventsAccessRequested>(
      _onAccessRequested,
      transformer: droppable(),
    );
    on<PhoneEventsSettingsChanged>(
      _onSettingsChanged,
      transformer: sequential(),
    );
    on<PhoneEventsHistoryCleared>(
      (_, emit) => emit(state.copyWith(entries: const [])),
    );
    on<_PhoneNotificationCaptured>(_onNotification, transformer: sequential());
    on<_PhoneCallChanged>(_onCall, transformer: sequential());
    on<_PhoneWatchEventReceived>(_onWatchEvent, transformer: sequential());
  }

  final ObserveNotificationsUseCase _observeNotifications;
  final ObservePhoneCallsUseCase _observeCalls;
  final ObserveWatchEventsUseCase _observeWatchEvents;
  final ForwardNotificationUseCase _forwardNotification;
  final ForwardIncomingCallUseCase _forwardCall;
  final ForwardMissedCallUseCase _forwardMissedCall;
  final AnswerCallerNameUseCase _answerCallerName;
  final DismissWatchCallUseCase _dismissWatchCall;
  final RejectCallFromWatchUseCase _rejectCall;
  final GetForwardingSettingsUseCase _getSettings;
  final SetForwardingSettingsUseCase _setSettings;
  final HasNotificationAccessUseCase _hasAccess;
  final OpenNotificationAccessUseCase _openAccess;
  final PressMediaKeyUseCase _pressMediaKey;

  final List<StreamSubscription<Object>> _subscriptions = [];

  @override
  Future<void> close() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    return super.close();
  }

  void _onStarted(PhoneEventsStarted event, Emitter<PhoneEventsState> emit) {
    if (_subscriptions.isNotEmpty) {
      return;
    }
    emit(state.copyWith(settings: _getSettings()));
    _subscriptions.addAll([
      _observeNotifications().listen(
        (notification) => add(_PhoneNotificationCaptured(notification)),
        onError: addError,
      ),
      _observeCalls().listen(
        (call) => add(_PhoneCallChanged(call)),
        onError: addError,
      ),
      _observeWatchEvents().listen(
        (watchEvent) => add(_PhoneWatchEventReceived(watchEvent)),
        onError: addError,
      ),
    ]);
    add(const PhoneEventsAccessChecked());
  }

  Future<void> _onAccessChecked(
    PhoneEventsAccessChecked event,
    Emitter<PhoneEventsState> emit,
  ) async {
    final result = await _hasAccess();
    emit(
      result.fold(
        (failure) => state.copyWith(failure: () => failure),
        (granted) => state.copyWith(hasNotificationAccess: granted),
      ),
    );
  }

  Future<void> _onAccessRequested(
    PhoneEventsAccessRequested event,
    Emitter<PhoneEventsState> emit,
  ) async {
    final result = await _openAccess();
    result.fold(
      (failure) => emit(state.copyWith(failure: () => failure)),
      (_) {},
    );
  }

  Future<void> _onSettingsChanged(
    PhoneEventsSettingsChanged event,
    Emitter<PhoneEventsState> emit,
  ) async {
    // The stored copy also holds apps learned since the last emit.
    final stored = _getSettings();
    final app = event.app;
    final settings = stored.copyWith(
      forwardNotifications:
          event.forwardNotifications ?? stored.forwardNotifications,
      forwardCalls: event.forwardCalls ?? stored.forwardCalls,
      hideMessageText: event.hideMessageText ?? stored.hideMessageText,
      mutedApps: app == null
          ? stored.mutedApps
          : stored.mutedApps.contains(app)
          ? stored.mutedApps.difference({app})
          : {...stored.mutedApps, app},
    );
    final result = await _setSettings(settings: settings);
    emit(
      result.fold(
        (failure) => state.copyWith(failure: () => failure),
        (_) => state.copyWith(settings: settings, failure: () => null),
      ),
    );
  }

  Future<void> _onNotification(
    _PhoneNotificationCaptured event,
    Emitter<PhoneEventsState> emit,
  ) async {
    if (state.isRepeat(notification: event.notification)) {
      return;
    }
    final entry = await _forwardNotification(
      notification: event.notification,
      duringCall: state.isInCall,
    );
    emit(state.record(entry: entry).copyWith(settings: _getSettings()));
  }

  Future<void> _onCall(
    _PhoneCallChanged event,
    Emitter<PhoneEventsState> emit,
  ) async {
    final call = event.call;
    if (call.state == CallState.ringing) {
      if (state.isSameRinging(call: call)) {
        return;
      }
      final isUpdate = state.ringing != null;
      emit(
        state.copyWith(
          ringing: () => call,
          isInCall: true,
          rejectedByWatch: isUpdate && state.rejectedByWatch,
        ),
      );
      final entry = await _forwardCall(incoming: call);
      emit(
        state
            .record(entry: entry, replacesLatestCall: isUpdate)
            .copyWith(
              watchShowsCall:
                  state.watchShowsCall ||
                  entry.delivery == DeliveryStatus.forwarded,
            ),
      );
      return;
    }
    final unanswered = call.state == CallState.idle && !state.rejectedByWatch
        ? state.ringing
        : null;
    emit(
      state.copyWith(
        ringing: () => null,
        isInCall: call.state == CallState.offHook,
      ),
    );
    if (state.watchShowsCall) {
      final result = await _dismissWatchCall();
      emit(
        state.copyWith(
          watchShowsCall: false,
          failure: () => result.getLeft().toNullable(),
        ),
      );
    }
    if (unanswered != null) {
      final entry = await _forwardMissedCall(missed: unanswered);
      emit(state.record(entry: entry));
    }
  }

  Future<void> _onWatchEvent(
    _PhoneWatchEventReceived event,
    Emitter<PhoneEventsState> emit,
  ) async {
    switch (event.event) {
      case WatchRejectCallRequested():
        if (state.ringing == null) {
          return;
        }
        emit(state.copyWith(rejectedByWatch: true));
        final result = await _rejectCall();
        emit(
          state.copyWith(
            rejectedByWatch: result.isRight(),
            failure: () => result.getLeft().toNullable(),
          ),
        );
      case WatchCallerNameRequested(:final number):
        final result = await _answerCallerName(number: number);
        emit(state.copyWith(failure: () => result.getLeft().toNullable()));
      case WatchMediaKeyPressed(:final key):
        final result = await _pressMediaKey(key: key);
        emit(state.copyWith(failure: () => result.getLeft().toNullable()));
      // The camera screen and the weather bloc listen for these themselves.
      case WatchShutterPressed() || WatchWeatherRequested():
        break;
    }
  }
}
