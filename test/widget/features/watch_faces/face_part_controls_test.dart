import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/features/watch_faces/domain/entities/face_design.dart';
import 'package:ultima_companion/features/watch_faces/domain/enums/face_hand_shape.dart';
import 'package:ultima_companion/features/watch_faces/domain/enums/face_info_source.dart';
import 'package:ultima_companion/features/watch_faces/domain/enums/face_ring_source.dart';
import 'package:ultima_companion/features/watch_faces/domain/enums/face_time_layout.dart';
import 'package:ultima_companion/features/watch_faces/domain/usecases/load_companion_face_slots_use_case.dart';
import 'package:ultima_companion/features/watch_faces/domain/usecases/pick_face_design_photo_use_case.dart';
import 'package:ultima_companion/features/watch_faces/presentation/bloc/face_designer_cubit.dart';
import 'package:ultima_companion/features/watch_faces/presentation/enums/face_part.dart';
import 'package:ultima_companion/features/watch_faces/presentation/views/widgets/face_designer/widgets_exports.dart';

import '../../helpers/test_app.dart';

class _LoadSlots extends Mock implements LoadCompanionFaceSlotsUseCase {}

class _Pick extends Mock implements PickFaceDesignPhotoUseCase {}

void main() {
  setUpAll(loadTestTranslations);

  late FaceDesignerCubit cubit;

  Future<void> pump(WidgetTester tester, FacePart part) async {
    tester.view.physicalSize = const Size(400, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    cubit = FaceDesignerCubit(loadSlots: _LoadSlots(), pickPhoto: _Pick());
    addTearDown(cubit.close);
    cubit.selectPart(part);
    await tester.pumpWidget(
      BlocProvider.value(
        value: cubit,
        child: MaterialApp(
          home: Scaffold(
            body: BlocBuilder<FaceDesignerCubit, FaceDesignerState>(
              builder: (context, state) => SingleChildScrollView(
                child: Column(
                  children: [
                    const FacePartStrip(selected: FacePart.start),
                    FacePartPanel(state: state),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> choose(WidgetTester tester, String row, int option) async {
    await tester.tap(find.byKey(Key(row)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key('settings_picker_option_$option')));
    await tester.pumpAndSettle();
  }

  // Colour rows only expose a semantics identifier.
  bool coloured(String key) => find
      .byWidgetPredicate(
        (widget) =>
            widget is Semantics && widget.properties.identifier == '${key}_0',
      )
      .evaluate()
      .isNotEmpty;

  bool shown(String key) => find.byKey(Key(key)).evaluate().isNotEmpty;

  test('the strip order matches the mockup', () {
    expect(FacePart.values.map((part) => part.name), [
      'start',
      'background',
      'hourHand',
      'minuteHand',
      'secondHand',
      'centre',
      'hourMarks',
      'minuteMarks',
      'numbers',
      'time',
      'top',
      'bottom',
      'left',
      'right',
      'ring1',
      'ring2',
    ]);
  });

  test('resetting a hand or the centre restores only that part', () {
    final edited = const FaceDesign().copyWith(
      hourHand: const FaceDesign().hourHand.copyWith(length: 20),
      capSize: 12,
      capColour: '#ffffff',
      top: const FaceDesign().top.copyWith(size: 30),
    );

    expect(
      FacePart.hourHand.reset(design: edited).hourHand,
      const FaceDesign().hourHand,
    );
    final centre = FacePart.centre.reset(design: edited);
    expect(centre.capSize, const FaceDesign().capSize);
    expect(centre.capColour, const FaceDesign().capColour);
    expect(centre.top.size, 30);
  });

  testWidgets('a slot source shows the controls it needs', (tester) async {
    await pump(tester, FacePart.left);
    expect(shown('face_text_source'), isTrue);
    expect(shown('face_text_size_field'), isFalse);

    // Order: none, date, month, steps, ...
    await choose(tester, 'face_text_source', 3);
    expect(cubit.state.design.left.source, FaceInfoSource.steps);
    expect(shown('face_text_size_field'), isTrue);
    expect(shown('face_text_unit'), isTrue);
    expect(shown('face_text_value'), isFalse);

    await choose(tester, 'face_text_source', 1);
    expect(cubit.state.design.left.source, FaceInfoSource.date);
    expect(shown('face_text_unit'), isFalse);

    await choose(tester, 'face_text_source', 10);
    expect(cubit.state.design.left.source, FaceInfoSource.text);
    expect(shown('face_text_value'), isTrue);
    expect(shown('face_text_unit'), isFalse);
  });

  testWidgets('hiding the time leaves only the choice', (tester) async {
    await pump(tester, FacePart.time);
    expect(shown('face_time_size_field'), isTrue);
    expect(shown('face_time_layout_2'), isTrue);

    await tester.tap(find.byKey(const Key('face_time_layout_2')));
    await tester.pumpAndSettle();

    expect(cubit.state.design.time.layout, FaceTimeLayout.hidden);
    expect(shown('face_time_layout_0'), isTrue);
    expect(shown('face_time_size_field'), isFalse);
    expect(shown('face_time_x_field'), isFalse);
  });

  testWidgets('the unit switch edits the slot', (tester) async {
    await pump(tester, FacePart.bottom);
    await tester.tap(find.byKey(const Key('face_text_unit')));
    await tester.pumpAndSettle();

    expect(cubit.state.design.bottom.unit, isFalse);
  });

  testWidgets('a ring source reveals its controls', (tester) async {
    await pump(tester, FacePart.ring1);
    expect(shown('face_ring_radius_field'), isFalse);

    await choose(tester, 'face_ring_source', 5);
    expect(cubit.state.design.ring1.source, FaceRingSource.seconds);
    expect(shown('face_ring_radius_field'), isTrue);
    expect(coloured('face_ring_track_colour'), isTrue);

    await tester.tap(find.byKey(const Key('face_ring_track')));
    await tester.pumpAndSettle();
    expect(cubit.state.design.ring1.track, isFalse);
    expect(coloured('face_ring_track_colour'), isFalse);
  });

  testWidgets('a hand follows its shape', (tester) async {
    await pump(tester, FacePart.minuteHand);
    expect(shown('face_hand_tail_field'), isTrue);
    expect(shown('face_hand_round_field'), isTrue);

    await choose(tester, 'face_hand_shape', 2);
    expect(cubit.state.design.minHand.shape, FaceHandShape.needle);
    expect(shown('face_hand_round_field'), isFalse);
    expect(shown('face_hand_tail_field'), isTrue);

    await choose(tester, 'face_hand_shape', 5);
    expect(shown('face_hand_tail_field'), isFalse);

    await choose(tester, 'face_hand_shape', 0);
    expect(shown('face_hand_length_field'), isFalse);
    expect(cubit.state.design.hourHand, const FaceDesign().hourHand);
  });

  testWidgets('hand controls edit that hand only', (tester) async {
    await pump(tester, FacePart.secondHand);
    await tester.enterText(
      find.byKey(const Key('face_hand_length_field')),
      '50',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('face_hand_hollow')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('face_hand_path')));
    await tester.pumpAndSettle();

    final hand = cubit.state.design.secHand;
    expect(hand.length, 50);
    expect(hand.hollow, isTrue);
    expect(hand.path, isTrue);
    expect(cubit.state.design.minHand, const FaceDesign().minHand);

    await tester.tap(find.byKey(const Key('face_part_reset')));
    await tester.pumpAndSettle();
    expect(cubit.state.design.secHand, const FaceDesign().secHand);
  });

  testWidgets('the cap is part of the centre', (tester) async {
    await pump(tester, FacePart.centre);
    expect(coloured('face_cap_colour'), isTrue);

    await tester.enterText(find.byKey(const Key('face_cap_size_field')), '0');
    await tester.pumpAndSettle();
    expect(cubit.state.design.capSize, 0);
    expect(coloured('face_cap_colour'), isFalse);
    expect(shown('face_disc_size_field'), isTrue);

    await tester.tap(find.byKey(const Key('face_part_reset')));
    await tester.pumpAndSettle();
    expect(cubit.state.design.capSize, const FaceDesign().capSize);
  });
}
