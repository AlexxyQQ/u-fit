import 'package:auto_route/auto_route.dart';

import '../../../../app/router/app_router.gr.dart';
import '../../../../config/constants/paths/app_path.dart';

abstract final class HomeRoutes {
  static const String path = AppPaths.home;

  static final route = AutoRoute(
    page: HomeRoute.page,
    path: path,
    children: [
      AutoRoute(
        page: WatchTabRoute.page,
        path: AppPaths.watchTab,
        initial: true,
      ),
      AutoRoute(page: FacesTabRoute.page, path: AppPaths.facesTab),
      AutoRoute(page: ExerciseTabRoute.page, path: AppPaths.exerciseTab),
      AutoRoute(page: SettingsTabRoute.page, path: AppPaths.settingsTab),
    ],
  );
}
