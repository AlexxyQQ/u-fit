import 'dart:typed_data';

import 'entities/watch_face_storage.dart';
import 'entities/watch_photo_layout.dart';

abstract interface class IWatchFaceProtocol {
  Stream<int> get slotChanges;

  Future<int> currentSlot();

  Future<void> selectSlot({required int slot});

  Future<WatchFaceStorage> storage();

  Future<WatchPhotoLayout> photoLayout();

  Future<void> setPhotoStyle({required WatchPhotoLayout layout});

  Stream<double> uploadFaceFile({required Uint8List bytes});

  Stream<double> installCustomFace({
    required Uint8List bytes,
    required int faceId,
  });

  Stream<double> uploadPhotoFace({
    required WatchPhotoLayout layout,
    required Uint8List imageRgba,
    required Uint8List thumbRgba,
  });

  Future<void> cancelUpload();
}
