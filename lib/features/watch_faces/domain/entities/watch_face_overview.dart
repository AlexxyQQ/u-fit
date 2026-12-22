import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/services/watch_link/domain/entities/watch_face_storage.dart';
import '../../../../core/services/watch_link/domain/entities/watch_photo_layout.dart';

part 'watch_face_overview.freezed.dart';

@freezed
abstract class WatchFaceOverview with _$WatchFaceOverview {
  const factory WatchFaceOverview({
    required int currentSlot,
    WatchFaceStorage? storage,
    WatchPhotoLayout? layout,
  }) = _WatchFaceOverview;
}
