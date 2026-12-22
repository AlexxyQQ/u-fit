import 'dart:typed_data';
import 'dart:ui' show Color;

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/features/watch_faces/domain/entities/companion_face_slot.dart';
import 'package:ultima_companion/features/watch_faces/domain/entities/face_background.dart';
import 'package:ultima_companion/features/watch_faces/domain/entities/face_design.dart';
import 'package:ultima_companion/features/watch_faces/domain/enums/face_fill.dart';
import 'package:ultima_companion/features/watch_faces/domain/enums/face_hand_shape.dart';
import 'package:ultima_companion/features/watch_faces/domain/usecases/load_companion_face_slots_use_case.dart';
import 'package:ultima_companion/features/watch_faces/domain/usecases/pick_face_design_photo_use_case.dart';
import 'package:ultima_companion/features/watch_faces/presentation/bloc/face_designer_cubit.dart';
import 'package:ultima_companion/features/watch_faces/presentation/bloc/watch_faces_bloc.dart';
import 'package:ultima_companion/features/watch_faces/presentation/enums/face_part.dart';
import 'package:ultima_companion/features/watch_faces/presentation/enums/face_preset.dart';

class _Load extends Mock implements LoadCompanionFaceSlotsUseCase {}

class _Pick extends Mock implements PickFaceDesignPhotoUseCase {}

void main() {
  late _Load load;
  late _Pick pick;
  late DateTime time;

  setUp(() {
    load = _Load();
    pick = _Pick();
    time = DateTime(2026);
  });

  FaceDesignerCubit build() =>
      FaceDesignerCubit(loadSlots: load, pickPhoto: pick, now: () => time);

  void disc(FaceDesignerCubit cubit, double size, {String field = 'size'}) =>
      cubit.edit(
        field: field,
        design: cubit.state.design.copyWith(
          disc: cubit.state.design.disc.copyWith(size: size),
        ),
      );

  void wait(int milliseconds) =>
      time = time.add(Duration(milliseconds: milliseconds));

  CompanionFaceSlot slot(int number, FaceDesign design) => CompanionFaceSlot(
    slot: number,
    name: design.name,
    bytes: Uint8List(1),
    faceId: number,
    design: design,
  );

  test('changes to one field within 800 ms are one undo step', () {
    final cubit = build();
    disc(cubit, 1);
    wait(800);
    disc(cubit, 2);
    wait(800);
    disc(cubit, 3);

    expect(cubit.state.history, hasLength(1));
    cubit.undo();
    expect(cubit.state.design, const FaceDesign());
  });

  test('a pause or another field starts a new step', () {
    final cubit = build();
    disc(cubit, 1);
    wait(801);
    disc(cubit, 2);
    disc(cubit, 3, field: 'other');

    expect(cubit.state.history, hasLength(3));
    cubit.undo();
    expect(cubit.state.design.disc.size, 2);
  });

  test('keeps 30 steps', () {
    final cubit = build();
    for (var i = 1; i <= 40; i++) {
      wait(1000);
      disc(cubit, i.toDouble());
    }

    expect(cubit.state.history, hasLength(FaceDesignerCubit.historyLimit));
    expect(cubit.state.history.first.design.disc.size, 10);
  });

  test('reset puts back only the open part and can be undone', () {
    final cubit = build()..selectPart(FacePart.centre);
    disc(cubit, 20);
    cubit.edit(
      field: 'name',
      design: cubit.state.design.copyWith(name: 'Mine'),
    );
    expect(cubit.state.canReset, isTrue);

    cubit.reset();
    expect(cubit.state.design, const FaceDesign(name: 'Mine'));
    expect(cubit.state.canReset, isFalse);
    cubit.undo();
    expect(cubit.state.design.disc.size, 20);
  });

  test('editing a preset makes a copy once', () {
    final cubit = build()..startFrom(preset: FacePreset.radar, name: 'Radar');
    disc(cubit, 4);
    disc(cubit, 5);

    expect(cubit.state.preset, isNull);
    expect(cubit.state.copiedFrom, 'Radar');
    expect(cubit.state.copies, 1);
  });

  test('a preset does not take the name of a changed saved copy', () {
    final edited = FacePreset.pill.design.copyWith(
      name: 'Pill',
      disc: FacePreset.pill.design.disc.copyWith(size: 9),
    );

    expect(
      const FaceDesignerState().freeName(
        preset: FacePreset.pill,
        base: 'Pill',
        saved: [slot(1, edited)],
      ),
      'Pill 2',
    );
    expect(
      const FaceDesignerState().freeName(
        preset: FacePreset.pill,
        base: 'Pill',
        saved: [slot(1, FacePreset.pill.design.copyWith(name: 'Pill'))],
      ),
      'Pill',
    );
  });

  test('opens the saved design of a slot', () async {
    const design = FaceDesign(name: 'Dusk');
    when(() => load()).thenAnswer((_) async => Right([slot(3, design)]));
    final cubit = build();
    await cubit.open(slot: 3);

    expect(cubit.state.design, design);
    expect(cubit.state.slot, 3);
    expect(cubit.state.canUndo, isFalse);
  });

  test('a picked photo fills the background', () async {
    when(() => pick()).thenAnswer((_) async => Right(Uint8List(2)));
    final cubit = build();
    await cubit.pickPhoto();

    expect(cubit.state.design.background.fill, FaceFill.photo);
    expect(cubit.state.design.background.photo, hasLength(2));
  });

  test('a saved design opens whole and starts a clean history', () async {
    final design = FaceDesign(
      name: 'Rich',
      background: FaceBackground(fill: FaceFill.photo, photo: Uint8List(3)),
      hourHand: const FaceDesign().hourHand.copyWith(
        shape: FaceHandShape.needle,
      ),
    );
    when(() => load()).thenAnswer((_) async => Right([slot(4, design)]));
    final cubit = build();
    await cubit.open(slot: 4);

    expect(cubit.state.design, design);
    expect(cubit.state.slot, 4);
    expect(cubit.state.history, isEmpty);
  });

  group('saving', () {
    const accent = Color(0xff112233);
    FaceDesignerState editing(FaceDesign design, {int? at}) =>
        FaceDesignerState(design: design, slot: at);

    test('a new design with a taken name gets a free one', () {
      final plan = editing(const FaceDesign(name: 'Mine')).plan(
        saved: [slot(1, const FaceDesign(name: 'Mine', capSize: 1))],
        freeSlot: 2,
      );
      expect(plan.design.name, 'Mine 2');
      expect(plan.slot, 2);
    });

    test('editing a saved design keeps its slot and name', () {
      final saved = slot(3, const FaceDesign(name: 'Mine'));
      final plan = editing(
        const FaceDesign(name: 'Mine', capSize: 9),
        at: 3,
      ).plan(saved: [saved], freeSlot: 1);
      expect(plan.design.name, 'Mine');
      expect(plan.slot, 3);
    });

    test('an empty name becomes the default and a long one is cut', () {
      final long = 'x' * FaceDesign.maxNameLength;
      final plan = editing(
        FaceDesign(name: long),
      ).plan(saved: [slot(1, FaceDesign(name: long, capSize: 1))], freeSlot: 2);
      expect(plan.design.name, hasLength(FaceDesign.maxNameLength));
      expect(plan.design.name.endsWith(' 2'), isTrue);
      expect(
        editing(
          const FaceDesign(name: '  '),
        ).plan(saved: [], freeSlot: 1).design.name,
        const FaceDesign().name,
      );
    });

    test('prepareSave remembers the slot without an undo step', () {
      final cubit = build();
      final save = cubit.prepareSave(
        faces: const WatchFacesState(),
        accent: accent,
        apply: true,
      );
      expect(save?.slot, 1);
      expect(save?.apply, isTrue);
      expect(cubit.state.slot, 1);
      expect(cubit.state.canUndo, isFalse);
    });

    test('prepareSave is null when every slot is used', () {
      final full = WatchFacesState(
        companionSlots: [
          for (var i = 1; i <= 7; i++) slot(i, FaceDesign(name: 'D$i')),
        ],
      );
      expect(build().prepareSave(faces: full, accent: accent), isNull);
    });

    test('an unchanged copy of a saved design is already saved', () {
      const design = FaceDesign(name: 'Mine');
      expect(editing(design).target(saved: [slot(5, design)])?.slot, 5);
    });
  });
}
