import 'package:auto_route/auto_route.dart';

import '../../../../app/router/app_router.gr.dart';
import '../../../../config/constants/paths/app_path.dart';

abstract final class WatchTestRoutes {
  static final route = AutoRoute(
    page: WatchTestRoute.page,
    path: AppPaths.watchTest,
  );

  static final logRoute = AutoRoute(
    page: WatchLogRoute.page,
    path: AppPaths.watchLog,
  );
}
