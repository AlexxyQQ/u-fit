import 'package:auto_route/auto_route.dart';

import '../../../../app/router/app_router.gr.dart';
import '../../../../config/constants/paths/app_path.dart';

abstract final class OnboardingRoutes {
  static const String path = AppPaths.onboarding;

  static final route = AutoRoute(page: OnboardingRoute.page, path: path);
}
