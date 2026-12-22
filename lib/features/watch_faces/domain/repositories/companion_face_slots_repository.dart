import 'dart:typed_data';

import '../../../../core/error/typedef.dart';
import '../entities/companion_face_slot.dart';
import '../entities/face_design.dart';

abstract interface class ICompanionFaceSlotsRepository {
  ResultFuture<List<CompanionFaceSlot>> load();
  ResultFuture<void> save({
    required int slot,
    required String name,
    required Uint8List bytes,
    required int faceId,
  });
  ResultFuture<void> saveDesign({
    required int slot,
    required FaceDesign design,
    required Uint8List bytes,
    required int faceId,
  });
  ResultFuture<void> delete({required int slot});
}
