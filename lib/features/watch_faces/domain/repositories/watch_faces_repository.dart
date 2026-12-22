import 'dart:typed_data';

import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/typedef.dart';
import '../../../../core/services/watch_link/domain/entities/watch_photo_layout.dart';
import '../entities/custom_face_pixels.dart';
import '../entities/picked_face_file.dart';
import '../entities/prepared_photo.dart';
import '../entities/watch_face_overview.dart';
import '../entities/watch_face_reading.dart';

abstract interface class IWatchFacesRepository {
  ResultFuture<WatchFaceOverview> loadOverview();

  Stream<Either<Failure, WatchFaceReading>> observeActiveFace();

  ResultFuture<int> selectSlot({required int slot});

  ResultFuture<WatchPhotoLayout> setPhotoStyle({
    required WatchPhotoLayout layout,
  });

  ResultFuture<PickedFaceFile?> pickFaceFile();

  ResultFuture<PreparedPhoto?> pickPhoto({required WatchPhotoLayout layout});

  ResultFuture<Uint8List?> pickDesignPhoto();

  Stream<Either<Failure, double>> uploadFaceFile({
    required PickedFaceFile file,
  });

  Stream<Either<Failure, double>> uploadPhotoFace({
    required WatchPhotoLayout layout,
    required PreparedPhoto photo,
  });

  Stream<Either<Failure, double>> installCustomFace({
    required Uint8List bytes,
    required int faceId,
  });

  ResultFuture<Uint8List> compileCustomFace({required CustomFacePixels pixels});

  ResultFuture<void> cancelUpload();
}
