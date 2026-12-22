import 'package:auto_route/auto_route.dart';

import '../../../../app/router/app_router.gr.dart';
import '../../../../config/constants/paths/app_path.dart';

abstract final class ExerciseRoutes {
  static const String livePath = AppPaths.exerciseLive;
  static const String workoutPath = AppPaths.exerciseWorkoutPattern;

  static final liveRoute = AutoRoute(
    page: LiveWorkoutRoute.page,
    path: livePath,
  );

  static final workoutRoute = AutoRoute(
    page: WorkoutRoute.page,
    path: workoutPath,
  );
}
