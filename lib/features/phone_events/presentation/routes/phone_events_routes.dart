import 'package:auto_route/auto_route.dart';

import '../../../../app/router/app_router.gr.dart';
import '../../../../config/constants/paths/app_path.dart';

abstract final class PhoneEventsRoutes {
  static const String path = AppPaths.phoneEvents;

  static final route = AutoRoute(page: PhoneEventsRoute.page, path: path);
}
