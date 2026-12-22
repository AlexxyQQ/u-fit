import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../app/router/app_router.gr.dart';
import '../../../../config/constants/gen/locale_keys.g.dart';
import '../../../health/presentation/enums/health_metric.dart';

enum DashboardLink {
  watchConnection(identifier: 'home_open_watch_button'),
  phoneEvents(identifier: 'home_open_phone_events_button'),
  health(identifier: 'home_open_health_button'),
  weather(identifier: 'home_open_weather_button'),
  camera(identifier: 'home_open_camera_button'),
  watchSettings(identifier: 'home_open_watch_settings_button'),
  watchTest(identifier: 'home_open_watch_test_button');

  const DashboardLink({required this.identifier});

  final String identifier;

  String get title => switch (this) {
    watchConnection => LocaleKeys.features_home_openWatch,
    phoneEvents => LocaleKeys.features_home_openPhoneEvents,
    health => LocaleKeys.features_home_openHealth,
    weather => LocaleKeys.features_home_openWeather,
    camera => LocaleKeys.features_home_openCamera,
    watchSettings => LocaleKeys.features_home_openWatchSettings,
    watchTest => LocaleKeys.features_home_openWatchTest,
  }.tr();

  IconData get icon => switch (this) {
    watchConnection => Icons.watch_outlined,
    phoneEvents => Icons.notifications_outlined,
    health => Icons.favorite_outline,
    weather => Icons.cloud_outlined,
    camera => Icons.camera_alt_outlined,
    watchSettings => Icons.tune_outlined,
    watchTest => Icons.science_outlined,
  };

  PageRouteInfo<void> get route => switch (this) {
    watchConnection => const WatchConnectionRoute(),
    phoneEvents => const PhoneEventsRoute(),
    health => HealthRoute(metric: HealthMetric.steps.name),
    weather => const WeatherRoute(),
    camera => const CameraRemoteRoute(),
    watchSettings => const WatchSettingsRoute(),
    watchTest => const WatchTestRoute(),
  };
}
