import 'package:freezed_annotation/freezed_annotation.dart';

import 'companion_face_slot.dart';

part 'active_watch_face.freezed.dart';

@freezed
abstract class ActiveWatchFace with _$ActiveWatchFace {
  const factory ActiveWatchFace({
    required int slot,
    int? faceId,
    CompanionFaceSlot? saved,
  }) = _ActiveWatchFace;
}
