import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/watch_face_storage.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/watch_photo_layout.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/watch_session_state.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/watch_session_phase.dart';
import 'package:ultima_companion/features/home/presentation/views/widgets/settings/settings_card.dart';
import 'package:ultima_companion/features/watch_faces/domain/entities/companion_face_slot.dart';
import 'package:ultima_companion/features/watch_faces/domain/entities/face_design.dart';
import 'package:ultima_companion/features/watch_faces/domain/entities/watch_face_overview.dart';
import 'package:ultima_companion/features/watch_faces/presentation/bloc/face_live_cubit.dart';
import 'package:ultima_companion/features/watch_faces/presentation/bloc/watch_faces_bloc.dart';
import 'package:ultima_companion/features/watch_faces/presentation/views/widgets/watch_faces/widgets_exports.dart';

import '../../helpers/dashboard_harness.dart';
import '../../helpers/face_live_harness.dart';
import '../../helpers/test_app.dart';

void main() {
  setUpAll(loadTestTranslations);

  late DashboardHarness harness;

  Future<void> pump(WidgetTester tester, WatchFacesState state) async {
    harness = DashboardHarness();
    when(() => harness.faces.state).thenReturn(state);
    await tester.pumpWidget(
      harness.wrap(
        MultiBlocProvider(
          providers: [
            BlocProvider<WatchFacesBloc>.value(value: harness.faces),
            BlocProvider<FaceLiveCubit>.value(value: FaceLiveHarness().cubit),
          ],
          child: const MaterialApp(
            home: Scaffold(body: FacesBody(padding: EdgeInsets.all(16))),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  CompanionFaceSlot slot(int number, {FaceDesign? design}) => CompanionFaceSlot(
    slot: number,
    name: design?.name ?? 'Old face',
    bytes: Uint8List(1),
    faceId: 100 + number,
    design: design,
  );

  Future<void> show(WidgetTester tester, String key) async {
    final finder = find.byKey(Key(key));
    await tester.scrollUntilVisible(
      finder,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await Scrollable.ensureVisible(tester.element(finder), alignment: 0.5);
    await tester.pumpAndSettle();
  }

  testWidgets('offline with nothing saved', (tester) async {
    await pump(tester, const WatchFacesState());

    expect(find.byKey(const Key('faces_title')), findsOneWidget);
    expect(find.textContaining('No watch paired yet.'), findsOneWidget);
    expect(find.byKey(const Key('watch_faces_slot_7')), findsOneWidget);
    expect(find.text('Built in'), findsNWidgets(5));
    await show(tester, 'watch_faces_saved_empty');
    expect(find.text('No saved designs yet.'), findsOneWidget);
    await show(tester, 'watch_faces_upload_photo_button');
  });

  testWidgets('marks the face on the watch and deletes after a confirm', (
    tester,
  ) async {
    await pump(
      tester,
      WatchFacesState(
        session: const WatchSessionState(phase: WatchSessionPhase.ready),
        overview: const WatchFaceOverview(
          currentSlot: 7,
          storage: WatchFaceStorage(
            activeFaceId: 101,
            maxBytes: 1,
            templateIds: [88],
          ),
        ),
        companionSlots: [
          slot(1, design: const FaceDesign(name: 'Dusk')),
          slot(2),
        ],
      ),
    );

    expect(find.text('✓ 7 · Design'), findsOneWidget);
    await show(tester, 'companion_face_slot_apply_2');
    expect(find.text('✓ On watch'), findsOneWidget);
    await tester.tap(find.byKey(const Key('companion_face_slot_apply_2')));
    verify(
      () => harness.faces.add(const WatchFacesCompanionSlotApplied(2)),
    ).called(1);

    await show(tester, 'companion_face_slot_delete_2');
    await tester.tap(find.byKey(const Key('companion_face_slot_delete_2')));
    await tester.pumpAndSettle();
    verifyNever(
      () => harness.faces.add(const WatchFacesCompanionSlotDeleted(2)),
    );
    await tester.tap(find.byKey(const Key('watch_faces_delete_accept')));
    await tester.pumpAndSettle();
    verify(
      () => harness.faces.add(const WatchFacesCompanionSlotDeleted(2)),
    ).called(1);
  });

  testWidgets('saved rows measure like .saved-row at 360x800', (tester) async {
    tester.view
      ..physicalSize = const Size(360, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pump(
      tester,
      WatchFacesState(
        companionSlots: [slot(1, design: const FaceDesign(name: 'Dusk'))],
      ),
    );
    await show(tester, 'companion_face_slot_apply_1');

    final row = tester.getRect(find.byKey(const Key('companion_face_slot_1')));
    final card = tester.getRect(find.byType(SettingsCard).last);
    // `.list-card` padding 6 16; `.saved-row` padding 10 0, 44 dial, gap 12.
    expect(row.left - card.left, 16);
    expect(row.top - card.top, 6);
    // The gallery above carries more previews: look only inside this row.
    final dial = tester.getRect(
      find.descendant(
        of: find.byKey(const Key('companion_face_slot_1')),
        matching: find.byType(FaceDesignPreview),
      ),
    );
    expect(dial.size, const Size.square(44));
    expect(dial.left, row.left);
    final edit = tester.getRect(
      find.byKey(const Key('companion_face_slot_edit_1')),
    );
    expect(edit.left - dial.right, 12);
    final apply = tester.getRect(
      find.byKey(const Key('companion_face_slot_apply_1')),
    );
    expect(apply.left - edit.right, 12);
    final remove = tester.getRect(
      find.byKey(const Key('companion_face_slot_delete_1')),
    );
    expect(remove.width, 36);
    expect(card.right - remove.right, 16);
  });

  testWidgets('fits a small phone with large text', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pump(
      tester,
      WatchFacesState(
        companionSlots: [
          slot(1, design: const FaceDesign(name: 'A rather long design name')),
        ],
      ),
    );

    await show(tester, 'watch_faces_upload_file_button');
    expect(tester.takeException(), isNull);
  });

  testWidgets('slot 5 renders live photo preview and updates with layout', (
    tester,
  ) async {
    await pump(tester, const WatchFacesState());

    final offlinePreview = tester.widget<PhotoPreview>(
      find.descendant(
        of: find.byKey(const Key('watch_faces_slot_5')),
        matching: find.byType(PhotoPreview),
      ),
    );
    expect(offlinePreview.diameter, FaceSlotTile.dialSize);
    expect(offlinePreview.timeAtBottom, isTrue);
    expect(
      find.descendant(
        of: find.byKey(const Key('watch_faces_slot_5')),
        matching: find.byIcon(Icons.photo_outlined),
      ),
      findsNothing,
    );

    const updatedLayout = WatchPhotoLayout(
      timePosition: 0,
      topContent: 3,
      bottomContent: 5,
      textColor: 0xf800,
      pictureMd5: '',
      width: 100,
      height: 100,
      thumbWidth: 50,
      thumbHeight: 50,
      compression: WatchPhotoLayout.uncompressed,
    );
    await pump(
      tester,
      const WatchFacesState(
        session: WatchSessionState(phase: WatchSessionPhase.ready),
        overview: WatchFaceOverview(currentSlot: 5, layout: updatedLayout),
      ),
    );

    final livePreview = tester.widget<PhotoPreview>(
      find.descendant(
        of: find.byKey(const Key('watch_faces_slot_5')),
        matching: find.byType(PhotoPreview),
      ),
    );
    expect(livePreview.timeAtBottom, isFalse);
    expect(livePreview.colour, const Color(0xffff3b30));
  });

  testWidgets('slot 7 renders active saved design or default starter dial', (
    tester,
  ) async {
    await pump(tester, const WatchFacesState());

    final starter = tester.widget<FaceDesignPreview>(
      find.descendant(
        of: find.byKey(const Key('watch_faces_slot_7')),
        matching: find.byType(FaceDesignPreview),
      ),
    );
    expect(starter.design, const FaceDesign());
    expect(
      find.descendant(
        of: find.byKey(const Key('watch_faces_slot_7')),
        matching: find.byIcon(Icons.brush_outlined),
      ),
      findsNothing,
    );

    const activeDesign = FaceDesign(name: 'Nightfall');
    await pump(
      tester,
      WatchFacesState(
        session: const WatchSessionState(phase: WatchSessionPhase.ready),
        overview: const WatchFaceOverview(
          currentSlot: 7,
          storage: WatchFaceStorage(
            activeFaceId: 102,
            maxBytes: 1,
            templateIds: [88],
          ),
        ),
        companionSlots: [
          slot(1, design: const FaceDesign(name: 'Dusk')),
          slot(2, design: activeDesign),
        ],
      ),
    );

    final liveDesign = tester.widget<FaceDesignPreview>(
      find.descendant(
        of: find.byKey(const Key('watch_faces_slot_7')),
        matching: find.byType(FaceDesignPreview),
      ),
    );
    expect(liveDesign.design, activeDesign);
  });
}
