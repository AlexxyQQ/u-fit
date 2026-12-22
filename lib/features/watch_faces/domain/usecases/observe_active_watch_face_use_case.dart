import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/failure.dart';
import '../entities/active_watch_face.dart';
import '../entities/companion_face_slot.dart';
import '../repositories/companion_face_slots_repository.dart';
import '../repositories/watch_faces_repository.dart';

@lazySingleton
class ObserveActiveWatchFaceUseCase {
  const ObserveActiveWatchFaceUseCase({
    required IWatchFacesRepository faces,
    required ICompanionFaceSlotsRepository slots,
  }) : _faces = faces,
       _slots = slots;

  static const int downloadedSlot = 7;

  final IWatchFacesRepository _faces;
  final ICompanionFaceSlotsRepository _slots;

  Stream<Either<Failure, ActiveWatchFace>> call() =>
      _faces.observeActiveFace().asyncMap((reading) async {
        final read = reading.toNullable();
        if (read == null) {
          return Left<Failure, ActiveWatchFace>(
            reading.getLeft().toNullable()!,
          );
        }
        final faceId = read.faceId;
        final saved = read.slot == downloadedSlot && faceId != null
            ? await _saved(faceId: faceId)
            : null;
        return Right<Failure, ActiveWatchFace>(
          ActiveWatchFace(slot: read.slot, faceId: faceId, saved: saved),
        );
      });

  Future<CompanionFaceSlot?> _saved({required int faceId}) async {
    final loaded = await _slots.load();
    return loaded
        .getOrElse((_) => const [])
        .where((slot) => slot.faceId == faceId)
        .firstOrNull;
  }
}
