import 'dart:typed_data';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/core/error/failure.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/watch_face_storage.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/watch_photo_layout.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/watch_session_state.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/watch_session_phase.dart';
import 'package:ultima_companion/features/watch_connection/domain/usecases/observe_watch_session_use_case.dart';
import 'package:ultima_companion/features/watch_faces/domain/entities/companion_face_slot.dart';
import 'package:ultima_companion/features/watch_faces/domain/entities/custom_face_pixels.dart';
import 'package:ultima_companion/features/watch_faces/domain/entities/face_design.dart';
import 'package:ultima_companion/features/watch_faces/domain/entities/prepared_photo.dart';
import 'package:ultima_companion/features/watch_faces/domain/entities/watch_face_overview.dart';
import 'package:ultima_companion/features/watch_faces/domain/usecases/cancel_face_upload_use_case.dart';
import 'package:ultima_companion/features/watch_faces/domain/usecases/compile_custom_face_use_case.dart';
import 'package:ultima_companion/features/watch_faces/domain/usecases/delete_companion_face_slot_use_case.dart';
import 'package:ultima_companion/features/watch_faces/domain/usecases/install_custom_face_use_case.dart';
import 'package:ultima_companion/features/watch_faces/domain/usecases/load_companion_face_slots_use_case.dart';
import 'package:ultima_companion/features/watch_faces/domain/usecases/load_watch_faces_use_case.dart';
import 'package:ultima_companion/features/watch_faces/domain/usecases/pick_face_file_use_case.dart';
import 'package:ultima_companion/features/watch_faces/domain/usecases/pick_face_photo_use_case.dart';
import 'package:ultima_companion/features/watch_faces/domain/usecases/save_face_design_use_case.dart';
import 'package:ultima_companion/features/watch_faces/domain/usecases/select_watch_face_use_case.dart';
import 'package:ultima_companion/features/watch_faces/domain/usecases/set_photo_style_use_case.dart';
import 'package:ultima_companion/features/watch_faces/domain/usecases/upload_face_file_use_case.dart';
import 'package:ultima_companion/features/watch_faces/domain/usecases/upload_photo_face_use_case.dart';
import 'package:ultima_companion/features/watch_faces/presentation/bloc/watch_faces_bloc.dart';
import 'package:ultima_companion/features/watch_faces/presentation/enums/watch_faces_notice.dart';

class _Observe extends Mock implements ObserveWatchSessionUseCase {}

class _LoadFaces extends Mock implements LoadWatchFacesUseCase {}

class _Select extends Mock implements SelectWatchFaceUseCase {}

class _Style extends Mock implements SetPhotoStyleUseCase {}

class _PickFile extends Mock implements PickFaceFileUseCase {}

class _PickPhoto extends Mock implements PickFacePhotoUseCase {}

class _UploadFile extends Mock implements UploadFaceFileUseCase {}

class _UploadPhoto extends Mock implements UploadPhotoFaceUseCase {}

class _Cancel extends Mock implements CancelFaceUploadUseCase {}

class _Install extends Mock implements InstallCustomFaceUseCase {}

class _LoadSlots extends Mock implements LoadCompanionFaceSlotsUseCase {}

class _Delete extends Mock implements DeleteCompanionFaceSlotUseCase {}

class _Compile extends Mock implements CompileCustomFaceUseCase {}

class _Save extends Mock implements SaveFaceDesignUseCase {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const design = FaceDesign(name: 'Mine');
  final bytes = Uint8List.fromList([1, 2]);
  CompanionFaceSlot saved(int slot, {FaceDesign? design}) => CompanionFaceSlot(
    slot: slot,
    name: design?.name ?? 'Slot $slot',
    bytes: bytes,
    faceId: slot,
    design: design,
  );

  late _Delete delete;
  late _Compile compile;
  late _Save save;

  setUpAll(() {
    registerFallbackValue(
      CustomFacePixels(
        background: Uint8List(0),
        digits: const [],
        digitWidth: 0,
        digitHeight: 0,
        positions: const [],
        thumbnail: Uint8List(0),
      ),
    );
    registerFallbackValue(Uint8List(0));
  });

  setUp(() {
    delete = _Delete();
    compile = _Compile();
    save = _Save();
    when(
      () => delete(slot: any(named: 'slot')),
    ).thenAnswer((_) async => const Right(null));
    when(
      () => compile(pixels: any(named: 'pixels')),
    ).thenAnswer((_) async => Right(bytes));
    when(
      () => save(
        slot: any(named: 'slot'),
        bytes: any(named: 'bytes'),
        design: design,
        faceId: any(named: 'faceId'),
      ),
    ).thenAnswer((_) async => const Right(null));
  });

  WatchFacesBloc build() => WatchFacesBloc(
    observeSession: _Observe(),
    loadFaces: _LoadFaces(),
    selectFace: _Select(),
    setPhotoStyle: _Style(),
    pickFile: _PickFile(),
    pickPhoto: _PickPhoto(),
    uploadFile: _UploadFile(),
    uploadPhoto: _UploadPhoto(),
    cancelUpload: _Cancel(),
    installCustomFace: _Install(),
    loadCompanionSlots: _LoadSlots(),
    deleteCompanionSlot: delete,
    compileFace: compile,
    saveDesign: save,
  );

  blocTest<WatchFacesBloc, WatchFacesState>(
    'deleting removes the slot',
    build: build,
    seed: () => WatchFacesState(companionSlots: [saved(1), saved(2)]),
    act: (bloc) => bloc.add(const WatchFacesCompanionSlotDeleted(1)),
    expect: () => [
      WatchFacesState(companionSlots: [saved(2)]),
    ],
  );

  blocTest<WatchFacesBloc, WatchFacesState>(
    'a failed delete keeps the slot and says so',
    build: build,
    setUp: () => when(
      () => delete(slot: 1),
    ).thenAnswer((_) async => const Left(Failure.unknown())),
    seed: () => WatchFacesState(companionSlots: [saved(1)]),
    act: (bloc) => bloc.add(const WatchFacesCompanionSlotDeleted(1)),
    verify: (bloc) {
      expect(bloc.state.companionSlots, [saved(1)]);
      expect(bloc.state.notice, WatchFacesNotice.failed);
    },
  );

  Future<WatchFacesState> saving(
    List<CompanionFaceSlot> existing, {
    int? slot,
  }) async {
    final bloc = build()
      // ignore: invalid_use_of_visible_for_testing_member
      ..emit(WatchFacesState(companionSlots: existing));
    addTearDown(bloc.close);
    final next = bloc.stream.first;
    bloc.add(
      WatchFacesDesignSaved(design: design, accent: Colors.red, slot: slot),
    );
    return next.timeout(const Duration(seconds: 10));
  }

  test('a new design takes the first free slot', () async {
    final state = await saving([saved(1), saved(3)]);
    expect(state.companionSlots.map((s) => s.slot), [1, 2, 3]);
    expect(state.companionSlots[1].design, design);
  });

  test('saving into a slot replaces that slot only', () async {
    final state = await saving([
      saved(5, design: design),
      saved(6, design: const FaceDesign(name: 'Other')),
    ], slot: 5);
    expect(state.companionSlots.map((s) => s.slot), [5, 6]);
    expect(state.companionSlots.first.bytes, bytes);
    expect(state.companionSlots.last.name, 'Other');
  });

  test('a new design never overwrites a saved one of the same name', () async {
    final state = await saving([saved(1, design: design)]);
    expect(state.companionSlots.map((s) => s.slot), [1, 2]);
  });

  test('applying a saved design installs it like the designer does', () async {
    final install = _Install();
    final loadFaces = _LoadFaces();
    when(
      () => loadFaces(),
    ).thenAnswer((_) async => const Left(Failure.unknown()));
    when(
      () => install(bytes: bytes, faceId: 2),
    ).thenAnswer((_) => Stream.value(const Right(1)));
    final bloc = WatchFacesBloc(
      observeSession: _Observe(),
      loadFaces: loadFaces,
      selectFace: _Select(),
      setPhotoStyle: _Style(),
      pickFile: _PickFile(),
      pickPhoto: _PickPhoto(),
      uploadFile: _UploadFile(),
      uploadPhoto: _UploadPhoto(),
      cancelUpload: _Cancel(),
      installCustomFace: install,
      loadCompanionSlots: _LoadSlots(),
      deleteCompanionSlot: delete,
      compileFace: compile,
      saveDesign: save,
    );
    addTearDown(bloc.close);
    bloc
      // ignore: invalid_use_of_visible_for_testing_member
      ..emit(
        WatchFacesState(
          session: const WatchSessionState(phase: WatchSessionPhase.ready),
          overview: const WatchFaceOverview(
            currentSlot: 7,
            storage: WatchFaceStorage(
              activeFaceId: 0,
              maxBytes: 1,
              templateIds: [88],
            ),
          ),
          companionSlots: [saved(2, design: design)],
        ),
      )
      ..add(const WatchFacesCompanionSlotApplied(2));
    await bloc.stream.firstWhere(
      (state) => state.notice == WatchFacesNotice.customApplied,
    );
    verify(() => install(bytes: bytes, faceId: 2)).called(1);
  });

  test('a design is on the watch only for its own face id', () {
    const state = WatchFacesState(
      session: WatchSessionState(phase: WatchSessionPhase.ready),
      overview: WatchFaceOverview(
        currentSlot: 7,
        storage: WatchFaceStorage(activeFaceId: 2, maxBytes: 1),
      ),
    );
    expect(state.isOnWatch(saved: saved(2, design: design)), isTrue);
    expect(state.isOnWatch(saved: saved(3, design: design)), isFalse);
    expect(
      state
          .copyWith(
            overview: () => const WatchFaceOverview(
              currentSlot: 3,
              storage: WatchFaceStorage(activeFaceId: 2, maxBytes: 1),
            ),
          )
          .isOnWatch(saved: saved(2, design: design)),
      isFalse,
    );
  });

  test('with all seven slots used a new design is refused', () async {
    final full = [for (var i = 1; i <= 7; i++) saved(i)];
    final state = await saving(full);
    expect(state.notice, WatchFacesNotice.failed);
    expect(state.companionSlots, full);
    verifyNever(() => compile(pixels: any(named: 'pixels')));
  });

  test('slot7Design resolves active face, slot 7, first saved, or starter', () {
    const dusk = FaceDesign(name: 'Dusk');
    const ember = FaceDesign(name: 'Ember');
    expect(const WatchFacesState().slot7Design, const FaceDesign());
    expect(
      WatchFacesState(companionSlots: [saved(1, design: dusk)]).slot7Design,
      dusk,
    );
    expect(
      WatchFacesState(
        companionSlots: [
          saved(1, design: dusk),
          saved(7, design: ember),
        ],
      ).slot7Design,
      ember,
    );
    expect(
      WatchFacesState(
        overview: const WatchFaceOverview(
          currentSlot: 1,
          storage: WatchFaceStorage(activeFaceId: 1, maxBytes: 1),
        ),
        companionSlots: [
          saved(1, design: dusk),
          saved(7, design: ember),
        ],
      ).slot7Design,
      dusk,
    );
  });

  test('photoLayout falls back to default when overview has no layout', () {
    expect(
      const WatchFacesState().photoLayout,
      WatchFacesState.defaultPhotoLayout,
    );
    const custom = WatchPhotoLayout(
      timePosition: 0,
      topContent: 2,
      bottomContent: 3,
      textColor: 0xf800,
      pictureMd5: '',
      width: 100,
      height: 100,
      thumbWidth: 50,
      thumbHeight: 50,
      compression: WatchPhotoLayout.uncompressed,
    );
    expect(
      const WatchFacesState(
        overview: WatchFaceOverview(currentSlot: 5, layout: custom),
      ).photoLayout,
      custom,
    );
  });

  test('successful photo upload stores uploadedPhoto on state', () async {
    final pickPhoto = _PickPhoto();
    final uploadPhoto = _UploadPhoto();
    const layout = WatchPhotoLayout(
      timePosition: 1,
      topContent: 1,
      bottomContent: 4,
      textColor: 0xffff,
      pictureMd5: '',
      width: 4,
      height: 4,
      thumbWidth: 2,
      thumbHeight: 2,
      compression: WatchPhotoLayout.uncompressed,
    );
    final photo = PreparedPhoto(
      imageRgba: Uint8List(4 * 4 * 4),
      thumbRgba: Uint8List(2 * 2 * 4),
    );
    when(() => pickPhoto(layout: layout)).thenAnswer((_) async => Right(photo));
    when(
      () => uploadPhoto(layout: layout, photo: photo),
    ).thenAnswer((_) => Stream.value(const Right(1)));
    final bloc = WatchFacesBloc(
      observeSession: _Observe(),
      loadFaces: _LoadFaces(),
      selectFace: _Select(),
      setPhotoStyle: _Style(),
      pickFile: _PickFile(),
      pickPhoto: pickPhoto,
      uploadFile: _UploadFile(),
      uploadPhoto: uploadPhoto,
      cancelUpload: _Cancel(),
      installCustomFace: _Install(),
      loadCompanionSlots: _LoadSlots(),
      deleteCompanionSlot: delete,
      compileFace: compile,
      saveDesign: save,
    );
    addTearDown(bloc.close);
    bloc
      // ignore: invalid_use_of_visible_for_testing_member
      ..emit(
        const WatchFacesState(
          session: WatchSessionState(phase: WatchSessionPhase.ready),
          overview: WatchFaceOverview(currentSlot: 5, layout: layout),
        ),
      )
      ..add(const WatchFacesPhotoUploadRequested());
    final done = await bloc.stream.firstWhere(
      (state) => state.notice == WatchFacesNotice.uploadDone,
    );
    expect(done.uploadedPhoto, photo);
  });
}
