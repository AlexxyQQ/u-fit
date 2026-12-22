/// What a text slot shows; mirrors the designer's "Shows" list.
enum FaceInfoSource {
  none,
  date,
  month,
  steps,
  heart,
  calories,
  distance,
  sleep,
  battery,
  weather,
  text;

  /// Whether the value changes after the face is installed, so the watch has
  /// to draw it rather than the phone baking it into the background.
  bool get isLive => this != none && this != text;

  /// Whether "Show the unit" applies; dates and your own text carry none.
  bool get hasUnit =>
      this != none && this != text && this != date && this != month;
}
