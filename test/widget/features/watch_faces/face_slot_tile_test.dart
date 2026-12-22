// ignore_for_file: avoid_hardcoded_strings_in_widgets

import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/watch_face_storage.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/watch_photo_layout.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/watch_session_state.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/watch_session_phase.dart';
import 'package:ultima_companion/features/watch_faces/domain/entities/companion_face_slot.dart';
import 'package:ultima_companion/features/watch_faces/domain/entities/face_design.dart';
import 'package:ultima_companion/features/watch_faces/domain/entities/prepared_photo.dart';
import 'package:ultima_companion/features/watch_faces/domain/entities/watch_face_overview.dart';
import 'package:ultima_companion/features/watch_faces/presentation/bloc/face_live_cubit.dart';
import 'package:ultima_companion/features/watch_faces/presentation/bloc/watch_faces_bloc.dart';
import 'package:ultima_companion/features/watch_faces/presentation/enums/face_slot_kind.dart';
import 'package:ultima_companion/features/watch_faces/presentation/views/widgets/watch_faces/face_design_preview.dart';
import 'package:ultima_companion/features/watch_faces/presentation/views/widgets/watch_faces/face_slot_grid.dart';
import 'package:ultima_companion/features/watch_faces/presentation/views/widgets/watch_faces/face_slot_tile.dart';
import 'package:ultima_companion/features/watch_faces/presentation/views/widgets/watch_faces/photo_preview.dart';

import '../../helpers/face_live_harness.dart';
import '../../helpers/test_app.dart';

void main() {
  setUpAll(loadTestTranslations);

  test('only the firmware faces carry artwork', () {
    for (final slot in [1, 2, 3, 4, 6]) {
      expect(FaceSlotKind.artwork(slot: slot), isNotNull);
    }
    expect(FaceSlotKind.artwork(slot: 5), isNull);
    expect(FaceSlotKind.artwork(slot: 7), isNull);
  });

  testWidgets('shows the artwork with its label, or the icon without', (
    tester,
  ) async {
    Future<void> pump({String? artwork}) => tester.pumpWidget(
      MaterialApp(
        home: FaceSlotTile(
          identifier: 'watch_faces_slot_1',
          label: 'Built in',
          icon: Icons.watch_outlined,
          artwork: artwork,
          artworkLabel: 'Preview of built-in face 1',
          selected: false,
          onTap: () {},
        ),
      ),
    );

    await pump(artwork: FaceSlotKind.artwork(slot: 1));
    expect(find.byType(Image), findsOneWidget);

    await pump();
    expect(find.byType(Image), findsNothing);
    expect(find.byIcon(Icons.watch_outlined), findsOneWidget);
  });

  testWidgets('renders a 56 circular preview with semantics instead of icon', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: FaceSlotTile(
          identifier: 'watch_faces_slot_5',
          label: '5 · Photo',
          icon: Icons.photo_outlined,
          preview: const ColoredBox(
            key: Key('custom_preview'),
            color: Colors.blue,
          ),
          artworkLabel: '5 · Photo',
          selected: true,
          onTap: () {},
        ),
      ),
    );

    expect(find.byKey(const Key('custom_preview')), findsOneWidget);
    expect(find.byIcon(Icons.photo_outlined), findsNothing);
    expect(
      tester.getSize(find.byKey(const Key('custom_preview'))),
      const Size.square(FaceSlotTile.dialSize),
    );
    expect(
      find.descendant(
        of: find.byType(ClipOval),
        matching: find.byKey(const Key('custom_preview')),
      ),
      findsOneWidget,
    );
  });

  testWidgets('FaceSlotGrid renders live 56 previews for slots 5 and 7', (
    tester,
  ) async {
    Future<void> pumpGrid(WatchFacesState state) async {
      await tester.pumpWidget(
        BlocProvider<FaceLiveCubit>.value(
          value: FaceLiveHarness().cubit,
          child: MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(child: FaceSlotGrid(state: state)),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    await pumpGrid(const WatchFacesState());

    final slot5Finder = find.byKey(const Key('watch_faces_slot_5'));
    final slot7Finder = find.byKey(const Key('watch_faces_slot_7'));
    final offlinePhoto = tester.widget<PhotoPreview>(
      find.descendant(of: slot5Finder, matching: find.byType(PhotoPreview)),
    );
    expect(offlinePhoto.diameter, FaceSlotTile.dialSize);
    expect(offlinePhoto.timeAtBottom, isTrue);
    expect(
      tester.getSize(
        find.descendant(of: slot5Finder, matching: find.byType(PhotoPreview)),
      ),
      const Size.square(FaceSlotTile.dialSize),
    );
    final starterDesign = tester.widget<FaceDesignPreview>(
      find.descendant(
        of: slot7Finder,
        matching: find.byType(FaceDesignPreview),
      ),
    );
    expect(starterDesign.design, const FaceDesign());
    expect(
      tester.getSize(
        find.descendant(
          of: slot7Finder,
          matching: find.byType(FaceDesignPreview),
        ),
      ),
      const Size.square(FaceSlotTile.dialSize),
    );

    const activeDesign = FaceDesign(name: 'Nightfall');
    const customLayout = WatchPhotoLayout(
      timePosition: 0,
      topContent: 3,
      bottomContent: 5,
      textColor: 0xf800,
      pictureMd5: '',
      width: 4,
      height: 4,
      thumbWidth: 2,
      thumbHeight: 2,
      compression: WatchPhotoLayout.uncompressed,
    );
    final photo = PreparedPhoto(
      imageRgba: Uint8List(4 * 4 * 4),
      thumbRgba: Uint8List.fromList(List<int>.filled(2 * 2 * 4, 255)),
    );

    await pumpGrid(
      WatchFacesState(
        session: const WatchSessionState(phase: WatchSessionPhase.ready),
        overview: const WatchFaceOverview(
          currentSlot: 7,
          layout: customLayout,
          storage: WatchFaceStorage(
            activeFaceId: 102,
            maxBytes: 1,
            templateIds: [88],
          ),
        ),
        uploadedPhoto: photo,
        companionSlots: [
          CompanionFaceSlot(
            slot: 2,
            name: activeDesign.name,
            bytes: Uint8List(1),
            faceId: 102,
            design: activeDesign,
          ),
        ],
      ),
    );

    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();

    final livePhoto = tester.widget<PhotoPreview>(
      find.descendant(of: slot5Finder, matching: find.byType(PhotoPreview)),
    );
    expect(livePhoto.timeAtBottom, isFalse);
    expect(livePhoto.colour, const Color(0xffff3b30));
    expect(
      find.descendant(of: slot5Finder, matching: find.byType(RawImage)),
      findsOneWidget,
    );

    final liveDesign = tester.widget<FaceDesignPreview>(
      find.descendant(
        of: slot7Finder,
        matching: find.byType(FaceDesignPreview),
      ),
    );
    expect(liveDesign.design, activeDesign);
  });
}
