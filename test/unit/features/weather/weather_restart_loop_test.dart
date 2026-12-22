import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/core/services/watch_link/data/watch_write_breaker_impl.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/watch_protocol_event.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/watch_weather.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/watch_condition.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/watch_option.dart';
import 'package:ultima_companion/core/services/watch_link/domain/watch_protocol.dart';
import 'package:ultima_companion/core/services/watch_link/domain/watch_settings_protocol.dart';
import 'package:ultima_companion/core/services/watch_link/domain/watch_write_breaker.dart';
import 'package:ultima_companion/features/watch_connection/domain/usecases/observe_watch_session_use_case.dart';
import 'package:ultima_companion/features/weather/data/data_sources/local/device_location_data_source.dart';
import 'package:ultima_companion/features/weather/data/data_sources/remote/open_meteo_data_source.dart';
import 'package:ultima_companion/features/weather/data/repositories/weather_repository_impl.dart';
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

import '../../../helpers/fake_watch_link.dart';
import '../../../helpers/fake_watch_session.dart';
import '../../../helpers/in_memory_preferences_store.dart';

class _Remote extends Mock implements OpenMeteoDataSource {}

class _Location extends Mock implements DeviceLocationDataSource {}

class _Protocol extends Mock implements IWatchProtocol {}

class _Settings extends Mock implements IWatchSettingsProtocol {}

class _Session extends Mock implements ObserveWatchSessionUseCase {}

void main() {
  const weather = WatchWeather(
    city: 'Kathmandu',
    condition: WatchCondition.cloudy,
    temperature: 20,
    sunrise: 360,
    sunset: 1080,
    days: [],
  );

  late InMemoryPreferencesStore store;
  late _Protocol protocol;
  late _Remote remote;
  late FakeWatchLink link;
  late StreamController<WatchProtocolEvent> events;
  late int sends;
  late bool reboots;

  setUpAll(() {
    registerFallbackValue(weather);
    registerFallbackValue(WatchOption.temperatureUnit);
  });

  setUp(() {
    store = InMemoryPreferencesStore()
      ..values['weather.city'] = 'Kathmandu'
      ..values['weather.interval'] = 'fiveMinutes';
    protocol = _Protocol();
    remote = _Remote();
    link = FakeWatchLink(session: FakeWatchSession(ready: false));
    events = StreamController.broadcast();
    sends = 0;
    reboots = true;
    when(() => protocol.events).thenAnswer((_) => events.stream);
    when(
      () => remote.fetch(city: any(named: 'city')),
    ).thenAnswer((_) async => weather);
    when(
      () => protocol.sendWeather(
        weather: any(named: 'weather'),
        fahrenheit: any(named: 'fahrenheit'),
      ),
    ).thenAnswer((_) async {
      sends++;
      if (reboots) {
        link.reboot();
      }
    });
  });

  tearDown(() => events.close());

  WeatherBloc start(FakeAsync async) {
    final clock = async.getClock(DateTime(2026)).now;
    final settings = _Settings();
    when(
      () => settings.readOption(option: any(named: 'option')),
    ).thenAnswer((_) async => [0]);
    final repository = WeatherRepositoryImpl(
      remote: remote,
      location: _Location(),
      preferences: store,
      protocol: protocol,
      settings: settings,
      breaker: WatchWriteBreakerImpl(
        transport: link,
        preferences: store,
        clock: clock,
      ),
      clock: clock,
    );
    final session = _Session();
    when(session.call).thenAnswer((_) => link.session.states);
    return WeatherBloc(
      observeSession: session,
      observeRequests: ObserveWeatherRequestsUseCase(repository: repository),
      observeMoves: ObserveWeatherMovesUseCase(repository: repository),
      getCity: GetWeatherCityUseCase(repository: repository),
      getSchedule: GetWeatherScheduleUseCase(repository: repository),
      saveSchedule: SaveWeatherScheduleUseCase(repository: repository),
      fetch: FetchWeatherUseCase(repository: repository),
      fetchLocal: FetchLocalWeatherUseCase(repository: repository),
      send: SendWeatherUseCase(repository: repository),
      getAttempt: GetWeatherAttemptUseCase(repository: repository),
      observeHold: ObserveWeatherHoldUseCase(repository: repository),
      clock: clock,
    )..add(const WeatherStarted());
  }

  void runFor({required FakeAsync async, required int minutes}) {
    for (var i = 0; i < minutes; i++) {
      events.add(const WatchWeatherRequested());
      async.elapse(const Duration(minutes: 1));
    }
  }

  test('a watch that reboots on each send gets a bounded number of them', () {
    fakeAsync((async) {
      final bloc = start(async);
      async.flushMicrotasks();
      link.attach();

      runFor(async: async, minutes: 120);

      expect(sends, IWatchWriteBreaker.strikeLimit);
      expect(link.drops, IWatchWriteBreaker.strikeLimit);
      expect(bloc.state.isPausedForSafety, isTrue);
    });
  });

  test('the bound survives an app restart', () {
    fakeAsync((async) {
      for (var run = 0; run < 4; run++) {
        final bloc = start(async);
        async.flushMicrotasks();
        link.attach();
        runFor(async: async, minutes: 30);
        unawaited(bloc.close());
        async.flushMicrotasks();
      }

      expect(sends, IWatchWriteBreaker.strikeLimit);
    });
  });

  test('send now still goes out while automatic weather is paused', () {
    fakeAsync((async) {
      final bloc = start(async);
      async.flushMicrotasks();
      link.attach();
      runFor(async: async, minutes: 30);
      reboots = false;

      bloc.add(const WeatherSyncRequested());
      async.flushMicrotasks();

      expect(sends, IWatchWriteBreaker.strikeLimit + 1);
      expect(bloc.state.isPausedForSafety, isFalse);
      runFor(async: async, minutes: 6);
      expect(sends, IWatchWriteBreaker.strikeLimit + 2);
    });
  });

  test('one drop does not stop automatic weather', () {
    fakeAsync((async) {
      final bloc = start(async);
      async.flushMicrotasks();
      link.attach();
      async.elapse(IWatchWriteBreaker.bootDelay);
      expect(link.drops, 1);
      reboots = false;

      runFor(async: async, minutes: 30);

      expect(sends, greaterThan(3));
      expect(bloc.state.isPausedForSafety, isFalse);
    });
  });
}
