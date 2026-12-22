import 'dart:async';
import 'dart:typed_data';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/core/presentation/presentation_exports.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/watch_face_storage.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/watch_session_state.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/watch_session_phase.dart';
import 'package:ultima_companion/features/home/presentation/views/widgets/settings/settings_card.dart';
import 'package:ultima_companion/features/watch_connection/domain/usecases/observe_watch_session_use_case.dart';
import 'package:ultima_companion/features/watch_faces/domain/entities/custom_face_pixels.dart';
import 'package:ultima_companion/features/watch_faces/domain/entities/face_design.dart';
import 'package:ultima_companion/features/watch_faces/domain/entities/watch_face_overview.dart';
import 'package:ultima_companion/features/watch_faces/domain/enums/face_info_source.dart';
import 'package:ultima_companion/features/watch_faces/domain/enums/face_ring_source.dart';
import 'package:ultima_companion/features/watch_faces/domain/usecases/cancel_face_upload_use_case.dart';
import 'package:ultima_companion/features/watch_faces/domain/usecases/compile_custom_face_use_case.dart';
import 'package:ultima_companion/features/watch_faces/domain/usecases/delete_companion_face_slot_use_case.dart';
import 'package:ultima_companion/features/watch_faces/domain/usecases/install_custom_face_use_case.dart';
import 'package:ultima_companion/features/watch_faces/domain/usecases/load_companion_face_slots_use_case.dart';
import 'package:ultima_companion/features/watch_faces/domain/usecases/load_watch_faces_use_case.dart';
import 'package:ultima_companion/features/watch_faces/domain/usecases/pick_face_design_photo_use_case.dart';
import 'package:ultima_companion/features/watch_faces/domain/usecases/pick_face_file_use_case.dart';
import 'package:ultima_companion/features/watch_faces/domain/usecases/pick_face_photo_use_case.dart';
import 'package:ultima_companion/features/watch_faces/domain/usecases/save_face_design_use_case.dart';
import 'package:ultima_companion/features/watch_faces/domain/usecases/select_watch_face_use_case.dart';
import 'package:ultima_companion/features/watch_faces/domain/usecases/set_photo_style_use_case.dart';
import 'package:ultima_companion/features/watch_faces/domain/usecases/upload_face_file_use_case.dart';
import 'package:ultima_companion/features/watch_faces/domain/usecases/upload_photo_face_use_case.dart';
import 'package:ultima_companion/features/watch_faces/presentation/bloc/face_designer_cubit.dart';
import 'package:ultima_companion/features/watch_faces/presentation/bloc/face_live_cubit.dart';
import 'package:ultima_companion/features/watch_faces/presentation/bloc/watch_faces_bloc.dart';
import 'package:ultima_companion/features/watch_faces/presentation/enums/face_part.dart';
import 'package:ultima_companion/features/watch_faces/presentation/enums/face_preset.dart';
import 'package:ultima_companion/features/watch_faces/presentation/views/screens/custom_watch_face_screen.dart';
import 'package:ultima_companion/features/watch_faces/presentation/views/widgets/watch_faces/widgets_exports.dart';

import '../../helpers/dashboard_harness.dart';
import '../../helpers/face_live_harness.dart';
import '../../helpers/test_app.dart';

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

class _Pick extends Mock implements PickFaceDesignPhotoUseCase {}

void main() {
  setUpAll(() {
    loadTestTranslations();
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
    registerFallbackValue(const FaceDesign());
    registerFallbackValue(const WatchFacesStarted());
  });

  late FaceDesignerCubit cubit;

  Future<void> pump(
    WidgetTester tester,
    WatchFacesBloc faces, {
    Size size = const Size(400, 850),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    cubit = FaceDesignerCubit(loadSlots: _LoadSlots(), pickPhoto: _Pick());
    addTearDown(cubit.close);
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<WatchFacesBloc>.value(value: faces),
          BlocProvider<FaceDesignerCubit>.value(value: cubit),
          BlocProvider<FaceLiveCubit>.value(value: FaceLiveHarness().cubit),
        ],
        child: const MaterialApp(home: CustomWatchFaceScreen()),
      ),
    );
    await tester.pumpAndSettle();
  }

  DashboardFaces mocked(WatchFacesState state) {
    final faces = DashboardFaces();
    whenListen(
      faces,
      const Stream<WatchFacesState>.empty(),
      initialState: state,
    );
    return faces;
  }

  bool enabled(WidgetTester tester, String key) =>
      tester.widget<ButtonStyleButton>(find.byKey(Key(key))).onPressed != null;

  testWidgets('offline: apply is disabled and says why', (tester) async {
    await pump(tester, mocked(const WatchFacesState()));

    final apply = find.descendant(
      of: find.byKey(const Key('face_designer_apply_button')),
      matching: find.byType(InkWell),
    );
    expect(tester.widget<InkWell>(apply).onTap, isNull);
    expect(find.text('Watch not connected'), findsWidgets);
    expect(enabled(tester, 'face_designer_undo'), isFalse);
    expect(enabled(tester, 'face_designer_save'), isTrue);
  });

  testWidgets('a connected watch with the format gets the design', (
    tester,
  ) async {
    final faces = mocked(
      const WatchFacesState(
        session: WatchSessionState(phase: WatchSessionPhase.ready),
        overview: WatchFaceOverview(
          currentSlot: 1,
          storage: WatchFaceStorage(
            activeFaceId: 1,
            maxBytes: 1,
            templateIds: [88],
          ),
        ),
      ),
    );
    await pump(tester, faces);
    await tester.tap(find.byKey(const Key('face_designer_apply_button')));

    final sent =
        verify(() => faces.add(captureAny())).captured.single
            as WatchFacesDesignSaved;
    expect(sent.apply, isTrue);
    expect(sent.design, const FaceDesign());
  });

  testWidgets('a change can be undone', (tester) async {
    await pump(tester, mocked(const WatchFacesState()));
    await tester.tap(find.byKey(const Key('face_preset_radar')));
    await tester.pumpAndSettle();

    expect(cubit.state.preset, FacePreset.radar);
    expect(find.text('Change anything to make your own copy.'), findsOneWidget);
    await tester.tap(find.byKey(const Key('face_designer_undo')));
    await tester.pumpAndSettle();
    expect(cubit.state.design, const FaceDesign());
  });

  testWidgets('a saved design shows in Saved designs', (tester) async {
    final save = _Save();
    final compile = _Compile();
    when(
      () => compile(pixels: any(named: 'pixels')),
    ).thenAnswer((_) async => Right(Uint8List(1)));
    when(
      () => save(
        slot: any(named: 'slot'),
        design: any(named: 'design'),
        bytes: any(named: 'bytes'),
        faceId: any(named: 'faceId'),
      ),
    ).thenAnswer((_) async => const Right(null));
    final bloc = WatchFacesBloc(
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
      deleteCompanionSlot: _Delete(),
      compileFace: compile,
      saveDesign: save,
    );
    await pump(tester, bloc);
    await tester.tap(find.byKey(const Key('face_designer_save')));
    for (var i = 0; i < 100 && bloc.state.companionSlots.isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
    }
    await tester.pumpAndSettle();

    expect(find.text('✓ Saved'), findsOneWidget);
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<WatchFacesBloc>.value(value: bloc),
          BlocProvider<FaceLiveCubit>.value(value: FaceLiveHarness().cubit),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: SavedDesignsSection(state: bloc.state, onEdit: (_) {}),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('My design'), findsOneWidget);
    unawaited(bloc.close());
  });

  testWidgets('studio measures like the mockup at 360x800', (tester) async {
    await pump(
      tester,
      mocked(const WatchFacesState()),
      size: const Size(360, 800),
    );
    Rect rect(Finder finder) => tester.getRect(finder);

    // `#dash-sub-faceStudio` padding 4 12 14, gap 10.
    final back = rect(find.byKey(const Key('face_designer_back')));
    expect(back.left, 12);
    expect(back.height, greaterThanOrEqualTo(44));
    final head = rect(find.byType(SettingsCard).first);
    expect(head.left, 12);
    expect(head.width, 336);
    // `.dash-studio-watch` 172, padding 12, gap 16.
    final watch = rect(find.byType(WatchPreview));
    expect(watch.size, const Size.square(172));
    expect(watch.left - head.left, 12);
    // The pills keep their 48 tap target, so the side column may be taller.
    expect(head.height, greaterThanOrEqualTo(172 + 24));
    final undo = rect(find.byKey(const Key('face_designer_undo')));
    expect(undo.left - watch.right, 16);
    expect(undo.height, greaterThanOrEqualTo(36));
    final save = rect(find.byKey(const Key('face_designer_save')));
    expect(save.width, undo.width);
    // `.part-strip` padding 4, chips 44 high with 12 side padding, gap 6.
    final chip = rect(find.byKey(const Key('face_part_start')));
    expect(chip.height, 44);
    expect(chip.top - head.bottom, 10 + 4);
    expect(chip.left, 12 + 4);
    final next = rect(find.byKey(const Key('face_part_background')));
    expect(next.left - chip.right, 6);
    // `.part-panel` fills the middle; `.primary-cta` is 46 high, full width.
    final panel = rect(find.byKey(const Key('face_designer_panel')));
    expect(panel.left, 12);
    final apply = rect(find.byKey(const Key('face_designer_apply_button')));
    expect(apply.height, greaterThanOrEqualTo(46));
    expect(apply.width, 336);
    expect(
      800 -
          apply.bottom -
          rect(find.byKey(const Key('face_designer_previous'))).height,
      14,
    );
  });

  for (final (name, size, scale) in [
    ('a phone', const Size(400, 850), 1.0),
    ('a small phone with large text', const Size(360, 640), 2.0),
  ]) {
    testWidgets('every part fits on $name', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pump(tester, mocked(const WatchFacesState()), size: size);
      var design = const FaceDesign();
      design = design.copyWith(
        disc: design.disc.copyWith(size: 20, line: 2),
        minuteMarks: design.hourMarks.copyWith(count: 60, rings: 2),
        top: design.top.copyWith(source: FaceInfoSource.text),
        ring1: design.ring1.copyWith(source: FaceRingSource.plain),
      );
      cubit.edit(field: 'all', design: design);

      for (final part in FacePart.values) {
        cubit.selectPart(part);
        await tester.pumpAndSettle();
        final scroll = find.byKey(const Key('face_designer_scroll'));
        await tester.drag(
          scroll.evaluate().isEmpty
              ? find.byKey(const Key('face_designer_panel'))
              : scroll,
          const Offset(0, -3000),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: part.name);
      }
    });
  }
}
