import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/watch_face_storage.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/watch_session_state.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/watch_session_phase.dart';
import 'package:ultima_companion/features/watch_faces/domain/entities/companion_face_slot.dart';
import 'package:ultima_companion/features/watch_faces/domain/entities/face_background.dart';
import 'package:ultima_companion/features/watch_faces/domain/entities/face_design.dart';
import 'package:ultima_companion/features/watch_faces/domain/entities/face_time.dart';
import 'package:ultima_companion/features/watch_faces/domain/entities/watch_face_overview.dart';
import 'package:ultima_companion/features/watch_faces/domain/enums/face_fill.dart';
import 'package:ultima_companion/features/watch_faces/domain/enums/face_hand_shape.dart';
import 'package:ultima_companion/features/watch_faces/domain/enums/face_time_layout.dart';
import 'package:ultima_companion/features/watch_faces/presentation/bloc/face_live_cubit.dart';
import 'package:ultima_companion/features/watch_faces/presentation/bloc/watch_faces_bloc.dart';
import 'package:ultima_companion/features/watch_faces/presentation/rendering/face_design_painter.dart';
import 'package:ultima_companion/features/watch_faces/presentation/views/widgets/watch_faces/face_design_preview.dart';
import 'package:ultima_companion/features/watch_faces/presentation/views/widgets/watch_faces/saved_designs_section.dart';

import '../../helpers/dashboard_harness.dart';
import '../../helpers/face_live_harness.dart';
import '../../helpers/test_app.dart';

const _png =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==';

void main() {
  setUpAll(loadTestTranslations);

  final rich = FaceDesign(
    name: 'Rich',
    background: FaceBackground(fill: FaceFill.photo, photo: base64Decode(_png)),
    time: const FaceTime(layout: FaceTimeLayout.hidden),
    hourHand: const FaceDesign().hourHand.copyWith(shape: FaceHandShape.needle),
  );

  CompanionFaceSlot slot(int number, FaceDesign design) => CompanionFaceSlot(
    slot: number,
    name: design.name,
    bytes: Uint8List(1),
    faceId: 100 + number,
    design: design,
  );

  WatchFacesState ready(
    List<CompanionFaceSlot> slots, {
    bool sending = false,
  }) => WatchFacesState(
    session: const WatchSessionState(phase: WatchSessionPhase.ready),
    overview: const WatchFaceOverview(
      currentSlot: 7,
      storage: WatchFaceStorage(
        activeFaceId: 101,
        maxBytes: 1,
        templateIds: [88],
      ),
    ),
    companionSlots: slots,
    uploadProgress: sending ? 0.5 : null,
  );

  late DashboardFaces bloc;

  Future<void> pump(
    WidgetTester tester,
    WatchFacesState state, {
    ValueChanged<int>? onEdit,
  }) async {
    bloc = DashboardFaces();
    when(() => bloc.state).thenReturn(state);
    await tester.pumpWidget(
      MaterialApp(
        home: MultiBlocProvider(
          providers: [
            BlocProvider<WatchFacesBloc>.value(value: bloc),
            BlocProvider<FaceLiveCubit>.value(value: FaceLiveHarness().cubit),
          ],
          child: Scaffold(
            body: SingleChildScrollView(
              child: SavedDesignsSection(
                state: state,
                onEdit: onEdit ?? (_) {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  bool enabled(WidgetTester tester, String key) =>
      tester.widget<OutlinedButton>(find.byKey(Key(key))).onPressed != null;

  testWidgets('tapping the name opens that saved design', (tester) async {
    int? opened;
    await pump(
      tester,
      ready([slot(3, rich)]),
      onEdit: (value) => opened = value,
    );
    await tester.tap(find.byKey(const Key('companion_face_slot_edit_3')));
    expect(opened, 3);
  });

  testWidgets('the dial paints the saved design with live data', (
    tester,
  ) async {
    await pump(tester, ready([slot(3, rich)]));
    final painter = tester
        .widgetList<CustomPaint>(
          find.descendant(
            of: find.byType(FaceDesignPreview),
            matching: find.byType(CustomPaint),
          ),
        )
        .map((paint) => paint.painter)
        .whereType<FaceDesignPainter>()
        .single;
    expect(painter.design, rich);
    expect(painter.live, isNotNull);
  });

  testWidgets('the design on the watch says so and cannot be applied', (
    tester,
  ) async {
    await pump(
      tester,
      ready([slot(1, rich), slot(2, rich.copyWith(name: 'Other'))]),
    );
    expect(find.text('✓ On watch'), findsOneWidget);
    expect(enabled(tester, 'companion_face_slot_apply_1'), isFalse);
    expect(enabled(tester, 'companion_face_slot_apply_2'), isTrue);
  });

  testWidgets('apply is off while offline or sending', (tester) async {
    await pump(tester, WatchFacesState(companionSlots: [slot(2, rich)]));
    expect(enabled(tester, 'companion_face_slot_apply_2'), isFalse);
    await pump(tester, ready([slot(2, rich)], sending: true));
    expect(enabled(tester, 'companion_face_slot_apply_2'), isFalse);
  });

  testWidgets('long names ellipsize at 360x800 and 2x text', (tester) async {
    tester.view
      ..physicalSize = const Size(360, 800)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final long = FaceDesign(name: 'W' * FaceDesign.maxNameLength);
    await pump(
      tester,
      ready([slot(1, long), slot(2, long.copyWith(name: 'M' * 24))]),
    );

    expect(tester.takeException(), isNull);
    final text = tester.widget<Text>(
      find.descendant(
        of: find.byKey(const Key('companion_face_slot_edit_2')),
        matching: find.byType(Text),
      ),
    );
    expect(text.overflow, TextOverflow.ellipsis);
    final delete = tester.getRect(
      find.byKey(const Key('companion_face_slot_delete_2')),
    );
    expect(delete.right, lessThanOrEqualTo(360));
  });
}
