import 'package:injectable/injectable.dart';

import '../../features/phone_events/presentation/bloc/phone_events_bloc.dart';
import '../../features/watch_connection/presentation/bloc/watch_connection_bloc.dart';
import '../../features/weather/presentation/bloc/weather_bloc.dart';
import 'watch_background_sync.dart';

@lazySingleton
class AppServices {
  AppServices({
    required this.connection,
    required this.phoneEvents,
    required this.weather,
    required WatchBackgroundSync sync,
  }) : _sync = sync;

  final WatchConnectionBloc connection;
  final PhoneEventsBloc phoneEvents;
  final WeatherBloc weather;
  final WatchBackgroundSync _sync;

  bool _started = false;

  void start() {
    if (_started) {
      return;
    }
    _started = true;
    connection.add(const WatchConnectionStarted());
    phoneEvents.add(const PhoneEventsStarted());
    weather.add(const WeatherStarted());
    _sync.start();
  }
}
