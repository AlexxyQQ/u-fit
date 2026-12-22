import '../../../../core/services/watch_link/domain/enums/face_live_kind.dart';
import '../../domain/enums/face_info_source.dart';

extension FaceInfoSourceLive on FaceInfoSource {
  /// The firmware number record that shows this source; null when the watch
  /// has none, so the phone bakes the text instead.
  FaceLiveKind? get numberKind => switch (this) {
    FaceInfoSource.steps => FaceLiveKind.steps,
    FaceInfoSource.heart => FaceLiveKind.heartRate,
    FaceInfoSource.calories => FaceLiveKind.calories,
    FaceInfoSource.distance => FaceLiveKind.distance,
    FaceInfoSource.battery => FaceLiveKind.battery,
    _ => null,
  };

  /// Whether the firmware draws a day-of-month plus a name for this source.
  bool get isCalendar =>
      this == FaceInfoSource.date || this == FaceInfoSource.month;

  /// Whether the watch has a record for this live source at all.
  bool get isNative => numberKind != null || isCalendar;

  /// Digits reserved for the widest value, so the baked unit never collides.
  int get maxDigits => switch (this) {
    FaceInfoSource.steps => 5,
    FaceInfoSource.calories => 4,
    _ => 3,
  };

  String get unitText => switch (this) {
    FaceInfoSource.steps => ' STEPS',
    FaceInfoSource.heart => ' BPM',
    FaceInfoSource.calories => ' KCAL',
    FaceInfoSource.distance => ' KM',
    FaceInfoSource.battery => '%',
    FaceInfoSource.sleep => ' SLEEP',
    _ => '',
  };
}
