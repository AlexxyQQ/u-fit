enum DriveBackupTrigger {
  manual,
  automatic;

  bool get interactive => this == manual;
}
