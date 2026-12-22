import 'package:auto_route/auto_route.dart';
import 'package:flutter/widgets.dart';
import 'package:injectable/injectable.dart';

import '../../core/presentation/design/app_motion.dart';

import '../../features/about_you/presentation/routes/about_you_routes.dart';
import '../../features/camera_remote/presentation/routes/camera_remote_routes.dart';
import '../../features/exercise/presentation/routes/exercise_routes.dart';
import '../../features/health/presentation/routes/health_routes.dart';
import '../../features/home/presentation/routes/home_routes.dart';
import '../../features/onboarding/presentation/routes/onboarding_routes.dart';
import '../../features/permission/presentation/routes/permission_routes.dart';
import '../../features/phone_events/presentation/routes/phone_events_routes.dart';

import '../../features/splash/presentation/routes/splash_routes.dart';
import '../../features/watch_connection/presentation/routes/watch_connection_routes.dart';
import '../../features/watch_faces/presentation/routes/watch_faces_routes.dart';
import '../../features/watch_settings/presentation/routes/watch_settings_routes.dart';
import '../../features/watch_test/presentation/routes/watch_test_routes.dart';
import '../../features/weather/presentation/routes/weather_routes.dart';

export 'app_router.gr.dart';

@Singleton(as: RootStackRouter)
@AutoRouterConfig(replaceInRouteName: 'Page|Screen|Wrapper,Route')
class AppRouter extends RootStackRouter {
  static const double rise = 8;

  @override
  RouteType get defaultRouteType => RouteType.custom(
    duration: AppMotion.base,
    reverseDuration: AppMotion.screen,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final eased = CurvedAnimation(
        parent: animation,
        curve: AppMotion.smooth,
        reverseCurve: Curves.linear,
      );
      return FadeTransition(
        opacity: eased,
        child: AppMotion.reduced(context)
            ? child
            : AnimatedBuilder(
                animation: eased,
                builder: (context, child) => Transform.translate(
                  offset: Offset(0, rise * (1 - eased.value)),
                  child: child,
                ),
                child: child,
              ),
      );
    },
  );

  @override
  List<AutoRoute> get routes => <AutoRoute>[
    SplashRoutes.route,
    HomeRoutes.route,
    OnboardingRoutes.route,
    WatchConnectionRoutes.route,
    PhoneEventsRoutes.route,
    WatchTestRoutes.route,
    WatchTestRoutes.logRoute,
    WatchFacesRoutes.route,
    WatchFacesRoutes.customFaceRoute,
    WatchSettingsRoutes.route,
    WatchSettingsRoutes.controlsRoute,
    WeatherRoutes.route,
    CameraRemoteRoutes.route,
    HealthRoutes.route,
    AboutYouRoutes.route,
    ExerciseRoutes.liveRoute,
    ExerciseRoutes.workoutRoute,

    PermissionRoutes.route,
  ];
}
