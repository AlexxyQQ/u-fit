import 'package:freezed_annotation/freezed_annotation.dart';

part 'watch_face_reading.freezed.dart';

@freezed
abstract class WatchFaceReading with _$WatchFaceReading {
  const factory WatchFaceReading({required int slot, int? faceId}) =
      _WatchFaceReading;
}
