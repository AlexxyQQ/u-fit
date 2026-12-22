enum AppPermission {
  notification,
  location,
  storage,
  camera,
  microphone,
  contacts,
  calendar,
  bluetooth,
  phone,
  activityRecognition;

  static AppPermission? tryParse(String? value) {
    for (final permission in values) {
      if (permission.name == value) {
        return permission;
      }
    }
    return null;
  }
}
