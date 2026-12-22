import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/core/error/failure.dart';
import 'package:ultima_companion/features/watch_faces/domain/entities/active_watch_face.dart';
import 'package:ultima_companion/features/watch_faces/domain/entities/companion_face_slot.dart';
import 'package:ultima_companion/features/watch_faces/domain/entities/watch_face_reading.dart';
import 'package:ultima_companion/features/watch_faces/domain/repositories/companion_face_slots_repository.dart';
import 'package:ultima_companion/features/watch_faces/domain/repositories/watch_faces_repository.dart';
import 'package:ultima_companion/features/watch_faces/domain/usecases/observe_active_watch_face_use_case.dart';

class _Faces extends Mock implements IWatchFacesRepository {}

class _Slots extends Mock implements ICompanionFaceSlotsRepository {}

void main() {
  final saved = CompanionFaceSlot(
    slot: 2,
    name: 'Mine',
    bytes: Uint8List(0),
    faceId: 99,
  );
  late _Faces faces;
  late _Slots slots;

  setUp(() {
    faces = _Faces();
    slots = _Slots();
    when(() => slots.load()).thenAnswer((_) async => Right([saved]));
  });

  Future<List<Either<Failure, ActiveWatchFace>>> run(
    List<Either<Failure, WatchFaceReading>> readings,
  ) {
    when(
      () => faces.observeActiveFace(),
    ).thenAnswer((_) => Stream.fromIterable(readings));
    return ObserveActiveWatchFaceUseCase(faces: faces, slots: slots)().toList();
  }

  test('matches the downloaded face to the saved design by its id', () async {
    final result = await run([
      const Right(WatchFaceReading(slot: 7, faceId: 99)),
    ]);
    expect(result.single.toNullable()?.saved, saved);
  });

  test(
    'leaves built-in slots and unknown ids without a saved design',
    () async {
      final result = await run([
        const Right(WatchFaceReading(slot: 3, faceId: 99)),
        const Right(WatchFaceReading(slot: 7, faceId: 5)),
        const Right(WatchFaceReading(slot: 7)),
      ]);
      expect(result.map((r) => r.toNullable()?.saved), [null, null, null]);
      expect(result.first.toNullable()?.slot, 3);
    },
  );

  test('passes a failed read through', () async {
    final result = await run([const Left(Failure.unknown())]);
    expect(result.single.isLeft(), isTrue);
  });
}
