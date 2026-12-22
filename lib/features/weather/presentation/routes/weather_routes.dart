import 'package:auto_route/auto_route.dart';

import '../../../../app/router/app_router.gr.dart';

abstract final class WeatherRoutes {
  static const String path = '/weather';

  static final route = AutoRoute(page: WeatherRoute.page, path: path);
}
