// ignore_for_file: avoid_hardcoded_strings_in_widgets

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ultima_companion/features/watch_faces/presentation/enums/face_slot_kind.dart';
import 'package:ultima_companion/features/watch_faces/presentation/views/widgets/watch_faces/face_slot_tile.dart';

void main() {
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
}
