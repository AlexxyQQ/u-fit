import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/services/watch_link/domain/entities/watch_weather.dart';
import '../../../../core/services/watch_link/domain/watch_write_breaker.dart';
import '../../../watch_connection/domain/usecases/observe_watch_session_use_case.dart';
import '../../domain/enums/weather_interval.dart';
import '../../domain/enums/weather_source.dart';
import '../../domain/usecases/fetch_local_weather_use_case.dart';
import '../../domain/usecases/fetch_weather_use_case.dart';
import '../../domain/usecases/get_weather_attempt_use_case.dart';
import '../../domain/usecases/get_weather_city_use_case.dart';
import '../../domain/usecases/get_weather_schedule_use_case.dart';
import '../../domain/usecases/observe_weather_hold_use_case.dart';
import '../../domain/usecases/observe_weather_moves_use_case.dart';
import '../../domain/usecases/observe_weather_requests_use_case.dart';
import '../../domain/usecases/save_weather_schedule_use_case.dart';
import '../../domain/usecases/send_weather_use_case.dart';
import '../enums/weather_interval_text.dart';
import '../enums/weather_trigger.dart';

part 'weather_event.dart';
part 'weather_state.dart';

@injectable
class WeatherBloc extends Bloc<WeatherEvent, WeatherState> {
  WeatherBloc({
    required ObserveWatchSessionUseCase observeSession,
    required ObserveWeatherRequestsUseCase observeRequests,
    required ObserveWeatherMovesUseCase observeMoves,
    required GetWeatherCityUseCase getCity,
    required GetWeatherScheduleUseCase getSchedule,
    required SaveWeatherScheduleUseCase saveSchedule,
    required FetchWeatherUseCase fetch,
    required FetchLocalWeatherUseCase fetchLocal,
    required SendWeatherUseCase send,
    required GetWeatherAttemptUseCase getAttempt,
    required ObserveWeatherHoldUseCase observeHold,
    @ignoreParam DateTime Function() clock = DateTime.now,
  }) : _getAttempt = getAttempt,
       _observeHold = observeHold,
       _clock = clock,
       _observeSession = observeSession,
       _observeRequests = observeRequests,
       _observeMoves = observeMoves,
       _getCity = getCity,
       _getSchedule = getSchedule,
       _saveSchedule = saveSchedule,
       _fetch = fetch,
       _fetchLocal = fetchLocal,
       _send = send,
       super(const WeatherState()) {
    on<WeatherStarted>(_onStarted, transformer: droppable());
    on<WeatherSyncRequested>(_onSync, transformer: sequential());
    on<WeatherScheduleChanged>(_onSchedule, transformer: sequential());
    on<WeatherHoldChanged>(
      (event, emit) => emit(state.copyWith(held: event.held)),
    );
  }

  final ObserveWatchSessionUseCase _observeSession;
  final ObserveWeatherRequestsUseCase _observeRequests;
  final ObserveWeatherMovesUseCase _observeMoves;
  final GetWeatherCityUseCase _getCity;
  final GetWeatherScheduleUseCase _getSchedule;
  final SaveWeatherScheduleUseCase _saveSchedule;
  final FetchWeatherUseCase _fetch;
  final FetchLocalWeatherUseCase _fetchLocal;
  final SendWeatherUseCase _send;
  final GetWeatherAttemptUseCase _getAttempt;
  final ObserveWeatherHoldUseCase _observeHold;
  final DateTime Function() _clock;

  static const Duration moveFloor = Duration(minutes: 30);
  static const Duration notReadyRetry = Duration(minutes: 1);

  final List<StreamSubscription<Object?>> _subscriptions = [];
  Timer? _timer;
  Timer? _boot;
  StreamSubscription<void>? _moves;
  bool _ready = false;
  bool _booted = false;

  void _onStarted(WeatherStarted event, Emitter<WeatherState> emit) {
    if (_subscriptions.isNotEmpty) {
      return;
    }
    final schedule = _getSchedule();
    emit(
      WeatherState(
        city: _getCity() ?? '',
        source: schedule.source,
        auto: schedule.auto,
        interval: schedule.interval,
      ),
    );
    _subscriptions.addAll([
      _observeSession().listen(
        (session) => _onReady(ready: session.phase.isReady),
        onError: addError,
      ),
      _observeRequests().listen((_) => _requestScheduled(), onError: addError),
      _observeHold().listen(
        (held) => add(WeatherHoldChanged(held: held)),
        onError: addError,
      ),
    ]);
    _follow();
  }

  void _onReady({required bool ready}) {
    if (ready == _ready) {
      _requestScheduled();
      return;
    }
    _ready = ready;
    _booted = false;
    _boot?.cancel();
    if (ready) {
      _boot = Timer(IWatchWriteBreaker.bootDelay, () {
        _booted = true;
        _requestScheduled();
      });
    }
  }

  void _requestScheduled() {
    if (_booted && state.auto) {
      add(const WeatherSyncRequested(trigger: WeatherTrigger.schedule));
    }
  }

  Duration _untilDue() {
    final last = _getAttempt();
    if (last == null) {
      return Duration.zero;
    }
    final since = _clock().difference(last);
    return since.isNegative
        ? Duration.zero
        : (state.interval.period ?? moveFloor) - since;
  }

  Future<void> _onSync(
    WeatherSyncRequested event,
    Emitter<WeatherState> emit,
  ) async {
    final automatic = event.trigger.isAutomatic;
    if (automatic && (!state.auto || !_booted || state.held)) {
      return;
    }
    if (event.trigger == WeatherTrigger.schedule) {
      final wait = _untilDue();
      if (wait > Duration.zero) {
        if (state.interval.period != null) {
          _schedule(wait: wait);
        }
        return;
      }
    }
    final source = state.source;
    final here = source == WeatherSource.here;
    final city = (event.city ?? state.city).trim();
    if (!here && city.isEmpty) {
      return;
    }
    emit(
      state.copyWith(
        city: city,
        busy: true,
        sent: () => null,
        failure: () => null,
      ),
    );
    final fetched = here ? await _fetchLocal() : await _fetch(city: city);
    await fetched.fold(
      (failure) async =>
          emit(state.copyWith(busy: false, failure: () => failure)),
      (weather) async {
        if (automatic && !_booted) {
          emit(state.copyWith(busy: false));
          return;
        }
        final sent = (await _send(
          weather: weather,
          automatic: automatic,
        )).isRight();
        emit(
          sent
              ? state.copyWith(
                  busy: false,
                  weather: weather,
                  sentAt: _clock(),
                  sentFrom: source,
                  sent: () => true,
                )
              : state.copyWith(busy: false, sent: () => false),
        );
      },
    );
    _schedule(wait: state.interval.period);
  }

  Future<void> _onSchedule(
    WeatherScheduleChanged event,
    Emitter<WeatherState> emit,
  ) async {
    final source = event.source ?? state.source;
    final auto = event.auto ?? state.auto;
    final picked = event.interval ?? state.interval;
    final interval =
        source == WeatherSource.city && picked == WeatherInterval.move
        ? WeatherInterval.hour
        : picked;
    final refresh = (source != state.source || (auto && !state.auto)) && _ready;
    final saved = await _saveSchedule(
      source: source,
      auto: auto,
      interval: interval,
    );
    emit(
      state.copyWith(
        source: source,
        auto: auto,
        interval: interval,
        failure: () => saved.fold((failure) => failure, (_) => null),
      ),
    );
    _follow();
    if (refresh) {
      add(const WeatherSyncRequested());
      return;
    }
    final next = state.nextAt;
    _schedule(
      wait: next == null
          ? (state.sentAt == null ? state.interval.period : null)
          : next.difference(_clock()),
    );
  }

  void _follow() {
    unawaited(_moves?.cancel());
    _moves = null;
    if (state.auto &&
        state.source == WeatherSource.here &&
        state.interval == WeatherInterval.move) {
      _moves = _observeMoves().listen((_) {
        if (_booted) {
          add(const WeatherSyncRequested(trigger: WeatherTrigger.movement));
        }
      }, onError: addError);
    }
  }

  void _schedule({required Duration? wait}) {
    _timer?.cancel();
    if (wait == null || !state.auto) {
      return;
    }
    _timer = Timer(wait.isNegative ? Duration.zero : wait, () {
      if (_booted) {
        _requestScheduled();
      } else {
        _schedule(wait: notReadyRetry);
      }
    });
  }

  @override
  Future<void> close() async {
    _timer?.cancel();
    _boot?.cancel();
    await _moves?.cancel();
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    return super.close();
  }
}
