enum WeatherTrigger {
  user,
  schedule,
  movement;

  bool get isAutomatic => this != WeatherTrigger.user;
}
