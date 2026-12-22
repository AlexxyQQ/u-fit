import 'package:auto_route/auto_route.dart';

import '../../../../app/router/app_router.gr.dart';
import '../../../../config/constants/paths/app_path.dart';

abstract final class WatchFacesRoutes {
  static const String path = AppPaths.watchFaces;

  static final route = AutoRoute(page: WatchFacesRoute.page, path: path);
  static final customFaceRoute = AutoRoute(
    page: CustomWatchFaceRoute.page,
    path: AppPaths.customWatchFace,
  );
}
