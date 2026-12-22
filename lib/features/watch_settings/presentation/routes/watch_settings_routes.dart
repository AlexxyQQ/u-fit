import 'package:auto_route/auto_route.dart';

import '../../../../app/router/app_router.gr.dart';

abstract final class WatchSettingsRoutes {
  static const String path = '/watch-settings';
  static final route = AutoRoute(page: WatchSettingsRoute.page, path: path);
  static final controlsRoute = AutoRoute(
    page: WatchControlsRoute.page,
    path: '$path/controls',
  );
}
