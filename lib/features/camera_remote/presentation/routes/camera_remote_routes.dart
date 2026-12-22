import 'package:auto_route/auto_route.dart';

import '../../../../app/router/app_router.gr.dart';

abstract final class CameraRemoteRoutes {
  static const String path = '/camera-remote';

  static final route = AutoRoute(page: CameraRemoteRoute.page, path: path);
}
