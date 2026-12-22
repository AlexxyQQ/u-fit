// import 'package:flutter/material.dart';
// import 'package:flutter_test/flutter_test.dart';
// import 'package:ultima_companion/app/theme/app_theme.dart';
// import 'package:ultima_companion/core/presentation/presentation_exports.dart';
// import 'package:ultima_companion/core/services/feedback/domain/feedback_service.dart';

// import '../../helpers/test_app.dart';

// void main() {
//   setUpAll(loadTestTranslations);

//   Widget gallery({
//     required List<String> events,
//     Brightness brightness = Brightness.dark,
//     SeedPreset seed = SeedPreset.orange,
//   }) => MaterialApp(
//     theme: AppTheme.buildTheme(brightness: brightness, seed: Color(seed.argb)),
//     builder: (context, child) => MediaQuery(
//       data: MediaQuery.of(context).copyWith(
//         textScaler: const TextScaler.linear(2),
//         disableAnimations: true,
//       ),
//       child: child!,
//     ),
//     home: Scaffold(
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(AppSpacing.xl),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.stretch,
//           children: [
//             const Center(child: ProgressDots(count: 5, current: 1)),
//             SegmentedChoice<String>(
//               identifier: 'units',
//               options: const ['Metric', 'Imperial'],
//               selected: 'Metric',
//               labelOf: (option) => option,
//               onSelected: events.add,
//             ),
//             PermissionRow(
//               identifier: 'allow_contacts',
//               title: 'Contacts',
//               message: "Show the caller's name.",
//               granted: false,
//               allowLabel: 'Allow',
//               grantedLabel: 'Allowed',
//               onAllow: () => events.add('allow'),
//             ),
//             PermissionRow(
//               identifier: 'allow_bluetooth',
//               title: 'Bluetooth',
//               message: 'Find and connect to the watch.',
//               granted: true,
//               allowLabel: 'Allow',
//               grantedLabel: 'Allowed',
//               onAllow: () {},
//             ),
//             Center(
//               child: SelectionTile(
//                 identifier: 'face_rotary',
//                 label: 'Rotary Arc',
//                 selected: true,
//                 onTap: () => events.add('face'),
//                 child: const SizedBox.square(dimension: 72),
//               ),
//             ),
//             SeedPicker(
//               identifier: 'colour',
//               selected: seed.argb,
//               onSelected: (argb) => events.add('$argb'),
//             ),
//             const Center(
//               child: TickRing(
//                 size: 240,
//                 searching: true,
//                 complete: false,
//                 child: WatchPreview(
//                   size: 190,
//                   semanticLabel: 'Watch',
//                   child: SizedBox(),
//                 ),
//               ),
//             ),
//             const Center(
//               child: Beat(
//                 child: ActivityRing(
//                   progress: 0.6,
//                   color: Colors.teal,
//                   child: DrawCheck(color: Colors.teal),
//                 ),
//               ),
//             ),
//             const Center(child: HourStrike()),
//             FilledButton(onPressed: () {}, child: const Text('Continue')),
//             OutlinedButton(onPressed: () {}, child: const Text('Back')),
//           ],
//         ),
//       ),
//     ),
//   );

//   for (final brightness in Brightness.values) {
//     for (final seed in SeedPreset.values) {
//       testWidgets(
//         'components are accessible: ${brightness.name}, ${seed.name}',
//         (tester) async {
//           tester.view
//             ..physicalSize = const Size(320, 2600)
//             ..devicePixelRatio = 1;
//           addTearDown(tester.view.reset);
//           final semantics = tester.ensureSemantics();

//           await tester.pumpWidget(
//             gallery(events: [], brightness: brightness, seed: seed),
//           );
//           await tester.pumpAndSettle();

//           expect(tester.takeException(), isNull);
//           await expectLater(tester, meetsGuideline(textContrastGuideline));
//           await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
//           await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
//           await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
//           semantics.dispose();
//         },
//       );
//     }
//   }

//   testWidgets('controls report what was chosen', (tester) async {
//     tester.view
//       ..physicalSize = const Size(400, 2600)
//       ..devicePixelRatio = 1;
//     addTearDown(tester.view.reset);
//     final events = <String>[];
//     await tester.pumpWidget(gallery(events: events));

//     await tester.tap(find.byKey(const Key('units_1')));
//     await tester.tap(find.byKey(const Key('allow_contacts')));
//     await tester.tap(find.byKey(const Key('face_rotary')));
//     await tester.tap(find.byKey(const Key('colour_blue')));

//     expect(events, ['Imperial', 'allow', 'face', '${SeedPreset.blue.argb}']);
//   });

//   testWidgets('entrance and sweep finish on the new content', (tester) async {
//     Widget app(String face) => MaterialApp(
//       home: ArcEntrance(
//         order: 2,
//         child: SweepReveal(child: Text(face, key: ValueKey(face))),
//       ),
//     );

//     await tester.pumpWidget(app('first'));
//     await tester.pumpAndSettle();
//     await tester.pumpWidget(app('second'));
//     await tester.pump(AppMotion.sweep ~/ 2);
//     expect(find.text('first'), findsOneWidget);
//     expect(find.text('second'), findsOneWidget);

//     await tester.pumpAndSettle();
//     expect(find.text('first'), findsNothing);
//     expect(find.text('second'), findsOneWidget);
//   });

//   testWidgets('presses, notches and success give feedback', (tester) async {
//     final feedback = _RecordingFeedback();
//     var searching = true;
//     late StateSetter update;
//     await tester.pumpWidget(
//       MaterialApp(
//         theme: AppTheme.dark,
//         home: FeedbackScope(
//           service: feedback,
//           sound: false,
//           child: Scaffold(
//             body: StatefulBuilder(
//               builder: (context, setState) {
//                 update = setState;
//                 return Column(
//                   children: [
//                     RaisedButton(
//                       identifier: 'go',
//                       label: 'Go',
//                       onPressed: () {},
//                     ),
//                     const RaisedButton(
//                       identifier: 'off',
//                       label: 'Off',
//                       onPressed: null,
//                     ),
//                     SegmentedChoice<String>(
//                       identifier: 'units',
//                       options: const ['Metric', 'Imperial'],
//                       selected: 'Metric',
//                       labelOf: (option) => option,
//                       onSelected: (_) {},
//                     ),
//                     TickRing(
//                       size: 120,
//                       searching: searching,
//                       complete: !searching,
//                       child: const SizedBox(),
//                     ),
//                   ],
//                 );
//               },
//             ),
//           ),
//         ),
//       ),
//     );

//     await tester.tap(find.byKey(const Key('go')));
//     await tester.tap(find.byKey(const Key('off')), warnIfMissed: false);
//     await tester.tap(find.byKey(const Key('units_1')));
//     await tester.pump(AppMotion.scanStep);
//     update(() => searching = false);
//     await tester.pumpAndSettle();

//     expect(feedback.cues, [
//       FeedbackCue.thock,
//       FeedbackCue.detent,
//       FeedbackCue.click,
//       FeedbackCue.chime,
//     ]);
//     expect(feedback.sounds, everyElement(isFalse));
//   });

//   testWidgets('a face change winds the watch and settles', (tester) async {
//     Widget app(String face) => MaterialApp(
//       home: WindTurn(trigger: face, child: Text(face)),
//     );

//     await tester.pumpWidget(app('first'));
//     await tester.pumpWidget(app('second'));
//     await tester.pump(AppMotion.turn ~/ 4);
//     expect(
//       tester.widget<Transform>(find.byType(Transform).first).transform,
//       isNot(Matrix4.identity()),
//     );

//     await tester.pumpAndSettle();
//     expect(
//       tester.widget<Transform>(find.byType(Transform).first).transform,
//       Matrix4.identity(),
//     );
//   });
// }

// class _RecordingFeedback implements IFeedbackService {
//   final List<FeedbackCue> cues = [];
//   final List<bool> sounds = [];

//   @override
//   Future<void> play({required FeedbackCue cue, required bool sound}) async {
//     cues.add(cue);
//     sounds.add(sound);
//   }
// }
