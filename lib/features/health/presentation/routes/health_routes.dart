import 'package:auto_route/auto_route.dart';

import '../../../../app/router/app_router.gr.dart';
import '../../../../config/constants/paths/app_path.dart';

abstract final class HealthRoutes {
  static const String path = AppPaths.healthPattern;

  static final route = AutoRoute(page: HealthRoute.page, path: path);
}
