/// What a ring measures; plain is a full, static ring.
enum FaceRingSource {
  none,
  plain,
  steps,
  calories,
  battery,
  seconds;

  /// Whether the filled part moves after the face is installed.
  bool get isLive => this != none && this != plain;
}
