import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/watch_face_storage.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/watch_link_state.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/watch_photo_layout.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/watch_session_state.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/watch_link_status.dart';
import 'package:ultima_companion/core/services/watch_link/domain/enums/watch_session_phase.dart';
import 'package:ultima_companion/features/home/presentation/views/widgets/dashboard/watch_banner.dart';
import 'package:ultima_companion/features/home/presentation/views/widgets/home/page_head.dart';
import 'package:ultima_companion/features/home/presentation/views/widgets/settings/settings_card.dart';
import 'package:ultima_companion/features/home/presentation/views/widgets/settings/settings_seg_control.dart';
import 'package:ultima_companion/features/watch_connection/presentation/bloc/watch_connection_bloc.dart';
import 'package:ultima_companion/features/watch_faces/domain/entities/watch_face_overview.dart';
import 'package:ultima_companion/features/watch_faces/presentation/bloc/face_live_cubit.dart';
import 'package:ultima_companion/features/watch_faces/presentation/bloc/watch_faces_bloc.dart';
import 'package:ultima_companion/features/watch_faces/presentation/views/widgets/watch_faces/widgets_exports.dart';

import '../../helpers/dashboard_harness.dart';
import '../../helpers/face_live_harness.dart';
import '../../helpers/test_app.dart';

void main() {
  setUpAll(() {
    loadTestTranslations();
    registerFallbackValue(const WatchFacesStarted());
  });

  const layout = WatchPhotoLayout(
    timePosition: 1,
    topContent: 1,
    bottomContent: 4,
    textColor: 0xffff,
    pictureMd5: '',
    width: 100,
    height: 100,
    thumbWidth: 50,
    thumbHeight: 50,
    compression: WatchPhotoLayout.uncompressed,
  );
  const ready = WatchFacesState(
    session: WatchSessionState(phase: WatchSessionPhase.ready),
    overview: WatchFaceOverview(
      currentSlot: 5,
      storage: WatchFaceStorage(
        activeFaceId: 1,
        maxBytes: 1,
        templateIds: [88],
      ),
      layout: layout,
    ),
  );

  const connected = WatchConnectionState(
    link: WatchLinkState(status: WatchLinkStatus.connected, deviceId: 'AA:BB'),
    session: WatchSessionState(phase: WatchSessionPhase.ready),
  );

  late DashboardHarness harness;

  Future<void> pump(
    WidgetTester tester,
    WatchFacesState state, {
    WatchConnectionState connection = const WatchConnectionState(),
  }) async {
    tester.view
      ..physicalSize = const Size(360, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    harness = DashboardHarness(connection: connection);
    when(() => harness.faces.state).thenReturn(state);
    await tester.pumpWidget(
      harness.wrap(
        MultiBlocProvider(
          providers: [
            BlocProvider<WatchFacesBloc>.value(value: harness.faces),
            BlocProvider<FaceLiveCubit>.value(value: FaceLiveHarness().cubit),
          ],
          child: const MaterialApp(
            home: Scaffold(
              // The Faces tab: `.phone-scroll-body` padding 8 20.
              body: FacesBody(padding: EdgeInsets.fromLTRB(20, 8, 20, 0)),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Rect rect(WidgetTester tester, Finder finder) => tester.getRect(finder);
  Finder key(String name) => find.byKey(Key(name));

  testWidgets('page head: kicker at the top, pill on the right', (
    tester,
  ) async {
    await pump(tester, const WatchFacesState());

    final head = rect(tester, find.byType(PageHead));
    expect(head.left, 20);
    expect(head.top, 8);
    final title = tester.widget<Text>(find.text('Watch faces'));
    expect(title.style?.fontSize, 24);
    expect(find.text('Faces on the watch'), findsOneWidget);
    // `.page-head`: space-between, bottoms aligned, gap 10. The test font is
    // wider than the real one, so the pill wraps here; check the rule instead.
    final wrap = tester.widget<Wrap>(
      find.descendant(of: find.byType(FacesHead), matching: find.byType(Wrap)),
    );
    expect(wrap.alignment, WrapAlignment.spaceBetween);
    expect(wrap.crossAxisAlignment, WrapCrossAlignment.end);
    expect(wrap.spacing, 10);
    expect(rect(tester, find.byType(FacesHead)).width, 320);
  });

  testWidgets('banner sits 16 under the head and 16 above the slots', (
    tester,
  ) async {
    await pump(tester, const WatchFacesState());

    final head = rect(tester, find.byType(FacesHead));
    final banner = rect(tester, find.byType(WatchBanner));
    expect(banner.left, 20);
    expect(banner.width, 320);
    expect(banner.top - head.bottom, 16);
    // `.watch-banner` padding 10 12.
    final text = rect(tester, find.textContaining('No watch paired'));
    expect(text.left - banner.left, 12);
    expect(text.top - banner.top, greaterThanOrEqualTo(10));
    expect(rect(tester, find.byType(FaceSlotGrid)).top - banner.bottom, 16);
  });

  testWidgets('no banner once the watch is connected', (tester) async {
    await pump(tester, ready, connection: connected);

    expect(find.byType(WatchBanner), findsNothing);
    final head = rect(tester, find.byType(FacesHead));
    expect(rect(tester, find.byType(FaceSlotGrid)).top - head.bottom, 16);
  });

  testWidgets('slot grid: 4 columns, gap 8, radius 16, 56 dial', (
    tester,
  ) async {
    await pump(tester, const WatchFacesState());

    final grid = rect(tester, find.byType(FaceSlotGrid));
    final first = rect(tester, key('watch_faces_slot_1'));
    final second = rect(tester, key('watch_faces_slot_2'));
    final fifth = rect(tester, key('watch_faces_slot_5'));
    // (320 - 3 * 8) / 4.
    expect(first.width, 74);
    expect(second.left - first.right, 8);
    expect(second.top, first.top);
    expect(fifth.left, first.left);
    expect(fifth.top - first.bottom, 8);
    expect(rect(tester, key('watch_faces_slot_4')).right, grid.right);
    // Seven slots: the last row holds three and leaves the fourth cell empty.
    expect(rect(tester, key('watch_faces_slot_7')).width, 74);
    // Every tile in a row is as tall as the tallest one.
    expect(second.height, first.height);

    final dial = rect(
      tester,
      find.descendant(
        of: key('watch_faces_slot_1'),
        matching: find.byType(ClipOval),
      ),
    );
    expect(dial.size, const Size.square(56));
    // `.dial-thumb-btn` padding 8 2 plus the 1.5 border.
    expect(dial.top - first.top, 9.5);
    expect(dial.center.dx, first.center.dx);

    final slot5Dial = rect(
      tester,
      find.descendant(
        of: key('watch_faces_slot_5'),
        matching: find.byType(PhotoPreview),
      ),
    );
    expect(slot5Dial.size, const Size.square(56));
    final slot7Dial = rect(
      tester,
      find.descendant(
        of: key('watch_faces_slot_7'),
        matching: find.byType(FaceDesignPreview),
      ),
    );
    expect(slot7Dial.size, const Size.square(56));

    final material = tester.widget<Material>(
      find
          .ancestor(
            of: key('watch_faces_slot_1'),
            matching: find.byType(Material),
          )
          .first,
    );
    final shape = material.shape! as RoundedRectangleBorder;
    expect(shape.borderRadius, BorderRadius.circular(16));
    expect(shape.side.width, 1.5);

    final label = tester.widget<Text>(
      find.descendant(
        of: key('watch_faces_slot_5'),
        matching: find.text('5 · Photo'),
      ),
    );
    expect(label.style?.fontSize, 11);
    expect(label.style?.fontWeight, FontWeight.w700);
  });

  testWidgets('slot note is 6 under the grid, the photo card 16 below it', (
    tester,
  ) async {
    await pump(tester, const WatchFacesState());

    final grid = rect(tester, find.byType(FaceSlotGrid));
    final note = rect(tester, find.textContaining('Slots 1–4 and 6'));
    expect(note.top - grid.bottom, 6);
    final card = rect(tester, key('watch_faces_photo_card'));
    expect(card.top - note.bottom, 16);
  });

  testWidgets('current slot is marked, an offline slot does nothing', (
    tester,
  ) async {
    await pump(tester, ready, connection: connected);

    expect(find.text('✓ 5 · Photo'), findsOneWidget);
    final active = tester.widget<Material>(
      find
          .ancestor(
            of: key('watch_faces_slot_5'),
            matching: find.byType(Material),
          )
          .first,
    );
    expect((active.shape! as RoundedRectangleBorder).side.width, 1.5);
    await tester.tap(key('watch_faces_slot_2'));
    verify(() => harness.faces.add(const WatchFacesSlotSelected(2))).called(1);
  });

  testWidgets('photo card: padding 18, 112 preview, controls stacked', (
    tester,
  ) async {
    await pump(tester, ready);

    final card = rect(tester, key('watch_faces_photo_card'));
    expect(card.left, 20);
    expect(card.width, 320);
    final title = rect(tester, key('watch_faces_photo_style'));
    expect(title.left - card.left, 18);
    expect(title.top - card.top, 18);
    expect(
      tester.widget<Text>(key('watch_faces_photo_style')).style?.fontSize,
      13,
    );

    final preview = rect(
      tester,
      find.descendant(
        of: key('watch_faces_photo_card'),
        matching: find.byType(PhotoPreview),
      ),
    );
    expect(preview.size, const Size.square(112));
    expect(preview.center.dx, card.center.dx);
    // `.photo-card` gap 10 from the title.
    expect(preview.top - title.bottom, 10);

    final seg = rect(tester, find.byType(SettingsSegControl<int>));
    // `.photo-top` gap 12; controls stretch to the card's content width.
    expect(seg.top - preview.bottom, 12);
    expect(seg.left - card.left, 18);
    expect(seg.width, 320 - 2 * 18);
    final above = rect(tester, key('watch_faces_photo_top'));
    final below = rect(tester, key('watch_faces_photo_bottom'));
    expect(above.top - seg.bottom, 0);
    expect(above.height, 52);
    expect(below.top - above.bottom, 0);
    expect(below.height, 52);
    expect(above.width, 320 - 2 * 18);

    final dots = [
      for (final code in [0xffff, 0x0000, 0xf800, 0x07e0, 0x001f, 0xffe0])
        rect(tester, key('watch_faces_photo_color_$code')),
    ];
    // `.dot-row`: 10 under the controls, spread edge to edge, 44 to tap.
    expect(dots.first.top - below.bottom, 10);
    expect(dots.first.height, 44);
    expect(dots.first.left - card.left, 18);
    expect(card.right - dots.last.right, 18);
    final gaps = [
      for (var i = 1; i < dots.length; i++) dots[i].left - dots[i - 1].right,
    ];
    expect(gaps.every((gap) => (gap - gaps.first).abs() < 0.01), isTrue);
    expect(gaps.first, greaterThanOrEqualTo(6));
  });

  testWidgets('photo buttons are a pair with a 10 gap', (tester) async {
    await pump(tester, ready);

    final dots = rect(tester, key('watch_faces_photo_color_65535'));
    final choose = rect(tester, key('watch_faces_upload_photo_button'));
    final apply = rect(tester, key('watch_faces_apply_photo_button'));
    final card = rect(tester, key('watch_faces_photo_card'));
    // 288 split around a 10 gap.
    expect(choose.width, 137);
    expect(apply.width, 137);
    expect(apply.left - choose.right, 10);
    expect(choose.left - card.left, 18);
    expect(choose.top - dots.bottom, 20 + 3);
    expect(find.text('Apply to watch'), findsOneWidget);
  });

  testWidgets('photo style is greyed out and inert while offline', (
    tester,
  ) async {
    await pump(tester, const WatchFacesState());

    double opacity(String id) => tester
        .widget<Opacity>(
          find.descendant(of: key(id), matching: find.byType(Opacity)).first,
        )
        .opacity;
    expect(opacity('watch_faces_photo_top'), 0.45);
    expect(
      tester
          .widget<Opacity>(
            find
                .ancestor(
                  of: key('watch_faces_photo_color_65535'),
                  matching: find.byType(Opacity),
                )
                .first,
          )
          .opacity,
      0.45,
    );
    await tester.ensureVisible(key('watch_faces_photo_color_63488'));
    await tester.pumpAndSettle();
    await tester.tap(key('watch_faces_photo_color_63488'));
    verifyNever(() => harness.faces.add(any()));
    expect(
      tester
          .widget<FilledButton>(key('watch_faces_apply_photo_button'))
          .onPressed,
      isNull,
    );
  });

  testWidgets('a colour or time position change sends the new style', (
    tester,
  ) async {
    await pump(tester, ready);

    await tester.ensureVisible(key('watch_faces_photo_color_63488'));
    await tester.pumpAndSettle();
    await tester.tap(key('watch_faces_photo_color_63488'));
    await tester.ensureVisible(key('watch_faces_photo_time_0'));
    await tester.pumpAndSettle();
    await tester.tap(key('watch_faces_photo_time_0'));
    final sent = verify(() => harness.faces.add(captureAny())).captured
        .whereType<WatchFacesPhotoStyleChanged>()
        .map((event) => event.layout)
        .toList();
    expect(sent[0].textColor, 0xf800);
    expect(sent[1].timePosition, 0);
  });

  testWidgets('the gallery and saved designs follow the photo card by 16', (
    tester,
  ) async {
    await pump(tester, ready);

    final card = rect(tester, key('watch_faces_photo_card'));
    final gallery = find.byKey(const Key('face_gallery'));
    expect(rect(tester, gallery).top - card.bottom, 16);
    expect(find.byType(SettingsCard), findsWidgets);
  });
}
