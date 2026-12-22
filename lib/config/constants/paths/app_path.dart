abstract final class AppPaths {
  static const String splashRoute = '/';
  static const String home = '/home';
  static const String watchTab = 'watch';
  static const String facesTab = 'faces';
  static const String exerciseTab = 'exercise';
  static const String settingsTab = 'settings';
  static const String onboarding = '/onboarding';
  static const String watch = '/watch';
  static const String phoneEvents = '/phone-events';
  static const String watchTest = '/watch-test';
  static const String watchLog = '/watch-test/log';
  static const String watchFaces = '/watch-faces';
  static const String customWatchFace = '/watch-faces/custom';
  static const String watchSettings = '/watch-settings';

  static const String permission = '/permission';
  static const String health = '/health';
  static const String aboutYou = '/about-you';
  static const String exerciseLive = '/exercise/live';
  static const String exerciseWorkout = '/exercise/workout';

  static const String permissionParam = 'permission';
  static const String healthParam = 'metric';
  static const String exerciseWorkoutParam = 'id';

  static const String permissionPattern = '$permission/:$permissionParam';
  static const String healthPattern = '$health/:$healthParam';
  static const String exerciseWorkoutPattern =
      '$exerciseWorkout/:$exerciseWorkoutParam';

  static String permissionPath(String permissionName) =>
      '$permission/$permissionName';

  static String exerciseWorkoutPath(String id) => '$exerciseWorkout/$id';
}
