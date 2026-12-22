import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/watch_session_state.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/watch_weather.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/watch_condition.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/watch_session_phase.dart';
import 'package:ultima_companion/core/services/watch_link/domain/watch_write_breaker.dart';
import 'package:ultima_companion/features/watch_connection/domain/usecases/observe_watch_session_use_case.dart';
import 'package:ultima_companion/features/weather/domain/enums/weather_interval.dart';
import 'package:ultima_companion/features/weather/domain/enums/weather_source.dart';
import 'package:ultima_companion/features/weather/domain/usecases/fetch_local_weather_use_case.dart';
import 'package:ultima_companion/features/weather/domain/usecases/fetch_weather_use_case.dart';
import 'package:ultima_companion/features/weather/domain/usecases/get_weather_attempt_use_case.dart';
import 'package:ultima_companion/features/weather/domain/usecases/get_weather_city_use_case.dart';
import 'package:ultima_companion/features/weather/domain/usecases/get_weather_schedule_use_case.dart';
import 'package:ultima_companion/features/weather/domain/usecases/observe_weather_hold_use_case.dart';
import 'package:ultima_companion/features/weather/domain/usecases/observe_weather_moves_use_case.dart';
import 'package:ultima_companion/features/weather/domain/usecases/observe_weather_requests_use_case.dart';
import 'package:ultima_companion/features/weather/domain/usecases/save_weather_schedule_use_case.dart';
import 'package:ultima_companion/features/weather/domain/usecases/send_weather_use_case.dart';
import 'package:ultima_companion/features/weather/presentation/bloc/weather_bloc.dart';

class _Session extends Mock implements ObserveWatchSessionUseCase {}

class _Requests extends Mock implements ObserveWeatherRequestsUseCase {}

class _City extends Mock implements GetWeatherCityUseCase {}

class _Schedule extends Mock implements GetWeatherScheduleUseCase {}

class _Save extends Mock implements SaveWeatherScheduleUseCase {}

class _Fetch extends Mock implements FetchWeatherUseCase {}

class _FetchLocal extends Mock implements FetchLocalWeatherUseCase {}

class _Moves extends Mock implements ObserveWeatherMovesUseCase {}

class _Send extends Mock implements SendWeatherUseCase {}

class _Attempt extends Mock implements GetWeatherAttemptUseCase {}

class _Hold extends Mock implements ObserveWeatherHoldUseCase {}

void main() {
  const weather = WatchWeather(
    city: 'Kathmandu',
    condition: WatchCondition.cloudy,
    temperature: 20,
    sunrise: 360,
    sunset: 1080,
    days: [],
  );

  late StreamController<WatchSessionState> sessions;
  late StreamController<void> requests;
  late StreamController<void> moves;
  late _FetchLocal fetchLocal;
  late _Schedule schedule;
  late _Save save;
  late _Fetch fetch;
  late _Send send;
  late DateTime? attemptedAt;
  late DateTime Function() now;

  setUpAll(() {
    registerFallbackValue(weather);
    registerFallbackValue(WeatherInterval.hour);
    registerFallbackValue(WeatherSource.city);
  });

  tearDown(() async {
    await sessions.close();
    await requests.close();
    await moves.close();
  });

  setUp(() {
    sessions = StreamController<WatchSessionState>.broadcast();
    requests = StreamController<void>.broadcast();
    moves = StreamController<void>.broadcast();
    fetchLocal = _FetchLocal();
    when(fetchLocal.call).thenAnswer((_) async => const Right(weather));
    schedule = _Schedule();
    save = _Save();
    fetch = _Fetch();
    send = _Send();
    attemptedAt = null;
    now = DateTime.now;
    when(() => schedule()).thenReturn((
      source: WeatherSource.city,
      auto: true,
      interval: WeatherInterval.fiveMinutes,
    ));
    when(
      () => save(
        source: any(named: 'source'),
        auto: any(named: 'auto'),
        interval: any(named: 'interval'),
      ),
    ).thenAnswer((_) async => const Right(null));
    when(
      () => fetch(city: any(named: 'city')),
    ).thenAnswer((_) async => const Right(weather));
    when(
      () => send(
        weather: any(named: 'weather'),
        automatic: any(named: 'automatic'),
      ),
    ).thenAnswer((_) async {
      attemptedAt = now();
      return const Right(null);
    });
  });

  WeatherBloc build() {
    final session = _Session();
    final watchRequests = _Requests();
    final city = _City();
    final moved = _Moves();
    when(moved.call).thenAnswer((_) => moves.stream);
    when(session.call).thenAnswer((_) => sessions.stream);
    when(watchRequests.call).thenAnswer((_) => requests.stream);
    when(city.call).thenReturn('Kathmandu');
    final attempt = _Attempt();
    when(attempt.call).thenAnswer((_) => attemptedAt);
    final hold = _Hold();
    when(hold.call).thenAnswer((_) => const Stream.empty());
    return WeatherBloc(
      observeSession: session,
      observeRequests: watchRequests,
      observeMoves: moved,
      getCity: city,
      getSchedule: schedule,
      saveSchedule: save,
      fetch: fetch,
      fetchLocal: fetchLocal,
      send: send,
      getAttempt: attempt,
      observeHold: hold,
      clock: now,
    );
  }

  test('sends again after the chosen interval while the watch is ready', () {
    fakeAsync((async) {
      now = async.getClock(DateTime(2026)).now;
      build().add(const WeatherStarted());
      async.flushMicrotasks();
      sessions.add(const WatchSessionState(phase: WatchSessionPhase.ready));
      async.elapse(IWatchWriteBreaker.bootDelay);
      verify(
        () => send(
          weather: weather,
          automatic: any(named: 'automatic'),
        ),
      ).called(1);

      async.elapse(WeatherInterval.fiveMinutes.period!);
      verify(
        () => send(
          weather: weather,
          automatic: any(named: 'automatic'),
        ),
      ).called(1);
    });
  });

  test('turning automatic updates off stops scheduled and watch sends', () {
    fakeAsync((async) {
      now = async.getClock(DateTime(2026)).now;
      final bloc = build()..add(const WeatherStarted());
      async.flushMicrotasks();
      sessions.add(const WatchSessionState(phase: WatchSessionPhase.ready));
      async.elapse(IWatchWriteBreaker.bootDelay);
      verify(
        () => send(
          weather: weather,
          automatic: any(named: 'automatic'),
        ),
      ).called(1);

      bloc.add(const WeatherScheduleChanged(auto: false));
      async.flushMicrotasks();
      requests.add(null);
      async
        ..flushMicrotasks()
        ..elapse(const Duration(hours: 2));

      verifyNever(
        () => send(
          weather: weather,
          automatic: any(named: 'automatic'),
        ),
      );
      verify(
        () => save(
          source: WeatherSource.city,
          auto: false,
          interval: WeatherInterval.fiveMinutes,
        ),
      ).called(1);
      expect(bloc.state.auto, isFalse);
    });
  });

  test('watch requests are answered once per chosen interval', () {
    fakeAsync((async) {
      now = async.getClock(DateTime(2026)).now;
      when(() => schedule()).thenReturn((
        source: WeatherSource.city,
        auto: true,
        interval: WeatherInterval.move,
      ));
      build().add(const WeatherStarted());
      async.flushMicrotasks();
      sessions.add(const WatchSessionState(phase: WatchSessionPhase.ready));
      async.elapse(IWatchWriteBreaker.bootDelay);
      verify(() => send(weather: weather, automatic: true)).called(1);

      requests
        ..add(null)
        ..add(null);
      async.flushMicrotasks();
      verifyNever(() => send(weather: weather, automatic: true));

      async.elapse(WeatherBloc.moveFloor);
      requests.add(null);
      async.flushMicrotasks();
      verify(() => send(weather: weather, automatic: true)).called(1);
    });
  });

  test('a reconnect inside the interval sends nothing', () {
    fakeAsync((async) {
      now = async.getClock(DateTime(2026)).now;
      build().add(const WeatherStarted());
      async.flushMicrotasks();
      sessions.add(const WatchSessionState(phase: WatchSessionPhase.ready));
      async.elapse(IWatchWriteBreaker.bootDelay);
      sessions.add(const WatchSessionState());
      async.flushMicrotasks();
      sessions.add(const WatchSessionState(phase: WatchSessionPhase.ready));
      async.elapse(IWatchWriteBreaker.bootDelay);

      verify(() => send(weather: weather, automatic: true)).called(1);
    });
  });

  test('send now goes out at once, even right after a connect', () {
    fakeAsync((async) {
      now = async.getClock(DateTime(2026)).now;
      attemptedAt = now();
      final bloc = build()..add(const WeatherStarted());
      async.flushMicrotasks();
      sessions.add(const WatchSessionState(phase: WatchSessionPhase.ready));
      async.flushMicrotasks();

      bloc.add(const WeatherSyncRequested());
      async.flushMicrotasks();

      verify(() => send(weather: weather, automatic: false)).called(1);
    });
  });

  test('keeps trying on schedule when the watch was away at the time', () {
    fakeAsync((async) {
      now = async.getClock(DateTime(2026)).now;
      build().add(const WeatherStarted());
      async.flushMicrotasks();
      sessions.add(const WatchSessionState(phase: WatchSessionPhase.ready));
      async.elapse(IWatchWriteBreaker.bootDelay);
      sessions.add(const WatchSessionState());
      async.flushMicrotasks();
      verify(
        () => send(
          weather: weather,
          automatic: any(named: 'automatic'),
        ),
      ).called(1);

      async.elapse(WeatherInterval.fiveMinutes.period!);
      verifyNever(
        () => send(
          weather: weather,
          automatic: any(named: 'automatic'),
        ),
      );

      sessions.add(const WatchSessionState(phase: WatchSessionPhase.ready));
      async.elapse(IWatchWriteBreaker.bootDelay);
      verify(
        () => send(
          weather: weather,
          automatic: any(named: 'automatic'),
        ),
      ).called(1);
    });
  });

  test('my location sends from where the phone is, again when it moves', () {
    fakeAsync((async) {
      now = async.getClock(DateTime(2026)).now;
      final bloc = build()..add(const WeatherStarted());
      async.flushMicrotasks();
      sessions.add(const WatchSessionState(phase: WatchSessionPhase.ready));
      async.elapse(IWatchWriteBreaker.bootDelay);
      bloc.add(
        const WeatherScheduleChanged(
          source: WeatherSource.here,
          interval: WeatherInterval.move,
        ),
      );
      async.flushMicrotasks();
      moves.add(null);
      async.flushMicrotasks();

      verify(fetchLocal.call).called(2);
      expect(bloc.state.sentFrom, WeatherSource.here);

      bloc.add(const WeatherScheduleChanged(source: WeatherSource.city));
      async.flushMicrotasks();
      expect(bloc.state.interval, WeatherInterval.hour);
    });
  });
}
