import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ultima_companion/features/watch_faces/domain/entities/face_design.dart';
import 'package:ultima_companion/features/watch_faces/domain/entities/face_live_data.dart';
import 'package:ultima_companion/features/watch_faces/presentation/bloc/face_live_cubit.dart';
import 'package:ultima_companion/features/watch_faces/presentation/rendering/face_design_painter.dart';
import 'package:ultima_companion/features/watch_faces/presentation/views/widgets/watch_faces/face_design_preview.dart';

import '../../helpers/face_live_harness.dart';

void main() {
  FaceLiveData? painted(WidgetTester tester) => tester
      .widgetList<CustomPaint>(
        find.descendant(
          of: find.byType(FaceDesignPreview),
          matching: find.byType(CustomPaint),
        ),
      )
      .map((paint) => paint.painter)
      .whereType<FaceDesignPainter>()
      .single
      .live;

  Widget host(FaceLiveCubit cubit, {bool show = true}) => MaterialApp(
    home: BlocProvider<FaceLiveCubit>.value(
      value: cubit,
      child: show
          ? const FaceDesignPreview(design: FaceDesign(), accent: Colors.blue)
          : const SizedBox(),
    ),
  );

  testWidgets('repaints with new live data and disposes cleanly', (
    tester,
  ) async {
    final harness = FaceLiveHarness();
    await tester.pumpWidget(host(harness.cubit));
    await tester.pump();
    expect(painted(tester)?.steps, FaceLiveData.sample.steps);

    harness.source.add(FaceLiveData(now: DateTime(2026), steps: 777));
    await tester.pump();
    await tester.pump();
    expect(painted(tester)?.steps, 777);

    await tester.pumpWidget(host(harness.cubit, show: false));
    harness.source.add(FaceLiveData(now: DateTime(2026), steps: 5));
    await tester.pump();

    expect(find.byType(FaceDesignPreview), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
