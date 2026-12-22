import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/watch_face_storage.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/watch_session_state.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/watch_session_phase.dart';
import 'package:ultima_companion/features/home/presentation/views/widgets/settings/settings_seg_control.dart';
import 'package:ultima_companion/features/watch_faces/domain/entities/face_design.dart';
import 'package:ultima_companion/features/watch_faces/domain/entities/face_template.dart';
import 'package:ultima_companion/features/watch_faces/domain/entities/watch_face_overview.dart';
import 'package:ultima_companion/features/watch_faces/domain/enums/face_template_category.dart';
import 'package:ultima_companion/features/watch_faces/presentation/bloc/face_live_cubit.dart';
import 'package:ultima_companion/features/watch_faces/presentation/bloc/watch_faces_bloc.dart';
import 'package:ultima_companion/features/watch_faces/presentation/views/widgets/watch_faces/widgets_exports.dart';

import '../../helpers/dashboard_harness.dart';
import '../../helpers/face_live_harness.dart';
import '../../helpers/test_app.dart';

void main() {
  setUpAll(loadTestTranslations);

  setUpAll(() => registerFallbackValue(const WatchFacesStarted()));

  const analog = FaceTemplate(
    id: 'fixture_analog',
    category: FaceTemplateCategory.analog,
    design: FaceDesign(),
  );
  const digital = FaceTemplate(
    id: 'fixture_digital',
    category: FaceTemplateCategory.digital,
    design: FaceDesign(),
  );
  const ready = WatchFacesState(
    session: WatchSessionState(phase: WatchSessionPhase.ready),
    overview: WatchFaceOverview(
      currentSlot: 7,
      storage: WatchFaceStorage(
        activeFaceId: 1,
        maxBytes: 1,
        templateIds: [88],
      ),
    ),
  );

  late DashboardHarness harness;
  FaceTemplate? edited;

  Future<void> pump(
    WidgetTester tester, {
    List<FaceTemplate> templates = const [analog, digital],
    WatchFacesState state = ready,
  }) async {
    edited = null;
    harness = DashboardHarness();
    when(() => harness.faces.state).thenReturn(state);
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<WatchFacesBloc>.value(value: harness.faces),
          BlocProvider<FaceLiveCubit>.value(value: FaceLiveHarness().cubit),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: FaceGallerySection(
                state: state,
                templates: templates,
                onEdit: (template) => edited = template,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  bool shown(String key) => find.byKey(Key(key)).evaluate().isNotEmpty;

  testWidgets('hides itself while no template exists', (tester) async {
    await pump(tester, templates: const []);

    expect(shown('face_gallery'), isFalse);
    expect(find.text('Ready-made faces'), findsNothing);
  });

  testWidgets('offers only the categories that have faces', (tester) async {
    await pump(tester);

    expect(find.text('Ready-made faces'), findsOneWidget);
    expect(
      find.text('Tap Apply to put a face on slot 7. Edit to make it yours.'),
      findsOneWidget,
    );
    expect(find.text('Analog'), findsOneWidget);
    expect(find.text('Digital'), findsOneWidget);
    expect(find.text('Unique'), findsNothing);
    expect(shown('face_gallery_tile_fixture_analog'), isTrue);
    expect(shown('face_gallery_tile_fixture_digital'), isFalse);

    await tester.tap(find.byKey(const Key('face_gallery_category_1')));
    await tester.pumpAndSettle();

    expect(shown('face_gallery_tile_fixture_analog'), isFalse);
    expect(shown('face_gallery_tile_fixture_digital'), isTrue);
  });

  testWidgets('apply saves and sends the design like the designer', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(
      find.byKey(const Key('face_gallery_apply_fixture_analog')),
    );

    final event =
        verify(() => harness.faces.add(captureAny())).captured.single
            as WatchFacesDesignSaved;
    expect(event.apply, isTrue);
    expect(event.slot, isNull);
    expect(event.design.name, 'features.watchFaces.templates.fixture_analog');
  });

  testWidgets('apply waits for a watch that can take it', (tester) async {
    await pump(tester, state: const WatchFacesState());

    await tester.tap(
      find.byKey(const Key('face_gallery_apply_fixture_analog')),
      warnIfMissed: false,
    );
    verifyNever(() => harness.faces.add(any()));
    await tester.tap(find.byKey(const Key('face_gallery_edit_fixture_analog')));
    expect(edited, analog);
  });

  testWidgets('tiles measure two to a row at 360x800', (tester) async {
    tester.view
      ..physicalSize = const Size(360, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pump(
      tester,
      templates: const [
        analog,
        FaceTemplate(
          id: 'fixture_analog_two',
          category: FaceTemplateCategory.analog,
          design: FaceDesign(),
        ),
      ],
    );

    final first = tester.getRect(
      find.byKey(const Key('face_gallery_tile_fixture_analog')),
    );
    final second = tester.getRect(
      find.byKey(const Key('face_gallery_tile_fixture_analog_two')),
    );
    // 360 - 2 * 16 padding = 328; two columns split it around a 16 gap.
    expect(first.width, 156);
    expect(second.left - first.right, 16);
    expect(second.top, first.top);
    final dial = tester.getRect(find.byType(FaceDesignPreview).first);
    // `.dial-gallery-tile`: 1.5 border, padding 14 10, an 84 dial centred.
    expect(dial.size, const Size.square(84));
    expect(dial.top - first.top, 14 + 1.5);
    expect(dial.center.dx, first.center.dx);
    final apply = tester.getRect(
      find.byKey(const Key('face_gallery_apply_fixture_analog')),
    );
    // The pills sit inside the padding; test fonts are wide enough to wrap them.
    expect(apply.left, greaterThanOrEqualTo(first.left + 10 + 1.5));
    expect(apply.right, lessThanOrEqualTo(first.right - 10 - 1.5));
    final edit = tester.getRect(
      find.byKey(const Key('face_gallery_edit_fixture_analog')),
    );
    expect(first.bottom - edit.bottom, 14 + 1.5);

    final title = tester.getRect(find.text('Ready-made faces'));
    final seg = tester.getRect(
      find.byType(SettingsSegControl<FaceTemplateCategory>),
    );
    // `.card-title` 13; `.seg-control` is 32 + 2 * 3 padding, full width.
    expect(
      tester.widget<Text>(find.text('Ready-made faces')).style?.fontSize,
      13,
    );
    expect(seg.height, greaterThanOrEqualTo(38));
    expect(seg.left, first.left);
    expect(seg.right, 344);
    expect(seg.top - title.bottom, greaterThan(0));
    expect(first.top - seg.bottom, 16);
    expect(tester.takeException(), isNull);
  });

  testWidgets('fits a small phone with large text', (tester) async {
    tester.view
      ..physicalSize = const Size(360, 640)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pump(tester);

    expect(tester.takeException(), isNull);
  });
}
