import 'package:auto_route/auto_route.dart';

import '../../../../app/router/app_router.gr.dart';
import '../../../../config/constants/paths/app_path.dart';

abstract final class WatchConnectionRoutes {
  static const String path = AppPaths.watch;

  static final route = AutoRoute(page: WatchConnectionRoute.page, path: path);
}
