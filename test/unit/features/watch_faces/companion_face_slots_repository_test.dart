import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ultima_companion/features/watch_faces/data/codecs/face_design_codec.dart';
import 'package:ultima_companion/features/watch_faces/data/repositories/companion_face_slots_repository_impl.dart';
import 'package:ultima_companion/features/watch_faces/domain/entities/face_background.dart';
import 'package:ultima_companion/features/watch_faces/domain/entities/face_design.dart';
import 'package:ultima_companion/features/watch_faces/domain/entities/face_numbers.dart';
import 'package:ultima_companion/features/watch_faces/domain/entities/face_ring.dart';
import 'package:ultima_companion/features/watch_faces/domain/entities/face_text.dart';
import 'package:ultima_companion/features/watch_faces/domain/entities/face_time.dart';
import 'package:ultima_companion/features/watch_faces/domain/enums/face_box.dart';
import 'package:ultima_companion/features/watch_faces/domain/enums/face_fill.dart';
import 'package:ultima_companion/features/watch_faces/domain/enums/face_hand_shape.dart';
import 'package:ultima_companion/features/watch_faces/domain/enums/face_info_source.dart';
import 'package:ultima_companion/features/watch_faces/domain/enums/face_number_script.dart';
import 'package:ultima_companion/features/watch_faces/domain/enums/face_number_set.dart';
import 'package:ultima_companion/features/watch_faces/domain/enums/face_ring_look.dart';
import 'package:ultima_companion/features/watch_faces/domain/enums/face_ring_source.dart';
import 'package:ultima_companion/features/watch_faces/domain/enums/face_time_layout.dart';
import 'package:ultima_companion/features/watch_faces/domain/enums/face_weight.dart';
import 'package:ultima_companion/features/watch_faces/presentation/templates/face_templates.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('plugins.flutter.io/path_provider');
  late Directory root;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('face_slots_test');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          if (call.method == 'getApplicationSupportDirectory') {
            return root.path;
          }
          return null;
        });
  });

  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    await root.delete(recursive: true);
  });

  test('persists distinct slots and replaces only the chosen slot', () async {
    const repository = CompanionFaceSlotsRepositoryImpl();
    final first = Uint8List.fromList([1, 2, 3]);
    expect(
      (await repository.saveDesign(
        slot: 1,
        design: const FaceDesign(name: 'One'),
        bytes: first,
        faceId: 101,
      )).isRight(),
      isTrue,
    );
    expect(
      (await repository.saveDesign(
        slot: 7,
        design: const FaceDesign(name: 'Seven'),
        bytes: Uint8List.fromList([7]),
        faceId: 107,
      )).isRight(),
      isTrue,
    );
    expect(
      (await repository.saveDesign(
        slot: 1,
        design: const FaceDesign(name: 'Replacement'),
        bytes: Uint8List.fromList([9]),
        faceId: 109,
      )).isRight(),
      isTrue,
    );
    final result = await const CompanionFaceSlotsRepositoryImpl().load();
    result.fold((failure) => fail('Load failed: $failure'), (slots) {
      expect(slots.map((slot) => slot.slot), [1, 7]);
      expect(slots.first.name, 'Replacement');
      expect(slots.first.bytes, [9]);
      expect(slots.first.faceId, 109);
      expect(slots.last.bytes, [7]);
    });
    expect(
      (await repository.saveDesign(
        slot: 8,
        design: const FaceDesign(name: ''),
        bytes: first,
        faceId: 1,
      )).isLeft(),
      isTrue,
    );
  });
  test('isolates damaged records and concurrent writes', () async {
    const repository = CompanionFaceSlotsRepositoryImpl();
    await Future.wait([
      repository.saveDesign(
        slot: 2,
        design: const FaceDesign(name: 'Two'),
        bytes: Uint8List.fromList([2]),
        faceId: 2,
      ),
      repository.saveDesign(
        slot: 3,
        design: const FaceDesign(name: 'Three'),
        bytes: Uint8List.fromList([3]),
        faceId: 3,
      ),
    ]);
    await File(
      '${root.path}/companion_face_slots/2.json',
    ).writeAsString('{damaged');
    final result = await repository.load();
    result.fold((failure) => fail('Load failed: $failure'), (slots) {
      expect(slots.map((slot) => slot.slot), [3]);
      expect(slots.single.bytes, [3]);
    });
  });
  test('concurrent writes to the same slot leave a complete record', () async {
    const repository = CompanionFaceSlotsRepositoryImpl();
    final results = await Future.wait([
      repository.saveDesign(
        slot: 1,
        design: const FaceDesign(name: 'First'),
        bytes: Uint8List.fromList([1]),
        faceId: 1,
      ),
      repository.saveDesign(
        slot: 1,
        design: const FaceDesign(name: 'Second'),
        bytes: Uint8List.fromList([2]),
        faceId: 2,
      ),
    ]);
    expect(results.every((result) => result.isRight()), isTrue);
    final result = await repository.load();
    result.fold((failure) => fail('Load failed: $failure'), (slots) {
      expect(slots, hasLength(1));
      expect(slots.single.bytes, [slots.single.faceId]);
    });
  });

  test('loads a record saved before designs existed', () async {
    const repository = CompanionFaceSlotsRepositoryImpl();
    final directory = Directory('${root.path}/companion_face_slots')
      ..createSync();
    File(
      '${directory.path}/4.json',
    ).writeAsStringSync('{"name":"Old","bytes":"AQI=","faceId":9}');
    File('${directory.path}/6.json').writeAsStringSync(
      '{"name":"Newer","bytes":"AQI=","faceId":8,"design":{"name":1}}',
    );
    final slots = (await repository.load()).getOrElse(
      (failure) => fail('Load failed: $failure'),
    );
    expect(slots.map((slot) => slot.name), ['Old', 'Newer']);
    expect(slots.map((slot) => slot.design), [null, null]);
  });
  test('keeps the whole design with the slot', () async {
    const repository = CompanionFaceSlotsRepositoryImpl();
    final design = FaceDesign(
      name: 'Mine',
      background: FaceBackground(
        fill: FaceFill.photo,
        zoom: 150,
        x: -12,
        photo: Uint8List.fromList([1, 2, 3]),
      ),
      time: const FaceTime(layout: FaceTimeLayout.stacked, box: FaceBox.pill),
      top: const FaceText(source: FaceInfoSource.text, text: 'HI', y: -40),
      ring1: const FaceRing(
        radius: 60,
        source: FaceRingSource.plain,
        look: FaceRingLook.dashed,
      ),
      numbers: const FaceNumbers(
        show: FaceNumberSet.all,
        script: FaceNumberScript.roman,
        weight: FaceWeight.medium,
      ),
    );
    await repository.saveDesign(
      slot: 1,
      design: design,
      bytes: Uint8List.fromList([1]),
      faceId: 1,
    );
    final slots = (await repository.load()).getOrElse(
      (failure) => fail('Load failed: $failure'),
    );
    expect(slots.single.design, design);
  });
  test('deletes only the chosen slot', () async {
    const repository = CompanionFaceSlotsRepositoryImpl();
    for (final slot in [1, 2]) {
      await repository.saveDesign(
        slot: slot,
        design: FaceDesign(name: '$slot'),
        bytes: Uint8List.fromList([slot]),
        faceId: slot,
      );
    }
    expect((await repository.delete(slot: 1)).isRight(), isTrue);
    expect((await repository.delete(slot: 1)).isRight(), isTrue);
    expect((await repository.delete(slot: 8)).isLeft(), isTrue);
    final slots = (await repository.load()).getOrElse(
      (failure) => fail('Load failed: $failure'),
    );
    expect(slots.map((slot) => slot.slot), [2]);
  });

  FaceDesign rich({required String name}) {
    const base = FaceDesign();
    return base.copyWith(
      name: name,
      background: FaceBackground(
        fill: FaceFill.photo,
        zoom: 130,
        x: 7,
        y: -9,
        dim: 25,
        photo: Uint8List.fromList(List.generate(300, (i) => i % 256)),
      ),
      time: const FaceTime(layout: FaceTimeLayout.hidden),
      hourHand: base.hourHand.copyWith(
        shape: FaceHandShape.number,
        hollow: true,
      ),
      minHand: base.minHand.copyWith(path: true, colour: '#10d48e'),
      secHand: base.secHand.copyWith(shape: FaceHandShape.none),
      capSize: 11,
      capColour: '#ffffff',
      top: base.top.copyWith(source: FaceInfoSource.distance, unit: false),
      ring1: base.ring1.copyWith(
        source: FaceRingSource.steps,
        look: FaceRingLook.dashed,
      ),
      ring2: base.ring2.copyWith(source: FaceRingSource.plain, track: false),
    );
  }

  Future<List<FaceDesign?>> reloaded() async =>
      (await const CompanionFaceSlotsRepositoryImpl().load())
          .getOrElse((failure) => fail('Load failed: $failure'))
          .map((slot) => slot.design)
          .toList();

  test('a rich design with a photo is equal after a restart', () async {
    final design = rich(name: 'Rich');
    await const CompanionFaceSlotsRepositoryImpl().saveDesign(
      slot: 3,
      design: design,
      bytes: Uint8List.fromList([1]),
      faceId: 5,
    );
    expect(await reloaded(), [design]);
  });

  test('all ready-made templates are equal after a restart', () async {
    for (final template in FaceTemplates.all) {
      final design = template.design.copyWith(name: template.id);
      await const CompanionFaceSlotsRepositoryImpl().saveDesign(
        slot: 1,
        design: design,
        bytes: Uint8List.fromList([1]),
        faceId: 5,
      );
      expect(await reloaded(), [design], reason: template.id);
    }
    expect(FaceTemplates.all, hasLength(15));
  });

  test('a design saved in the old format still loads', () async {
    final old = FaceDesignCodec.encode(design: rich(name: 'Old'))
      ..remove('hourHand')
      ..remove('minHand')
      ..remove('secHand')
      ..remove('capSize')
      ..remove('capColour');
    final directory = Directory('${root.path}/companion_face_slots')
      ..createSync();
    File('${directory.path}/2.json').writeAsStringSync(
      jsonEncode({'name': 'Old', 'bytes': 'AQI=', 'faceId': 9, 'design': old}),
    );
    final designs = await reloaded();
    expect(designs.single?.name, 'Old');
    expect(designs.single?.hourHand.shape, FaceHandShape.none);
    expect(designs.single?.background.photo, isNotNull);
  });

  test('damaged entries are skipped and the rest still load', () async {
    final directory = Directory('${root.path}/companion_face_slots')
      ..createSync();
    File('${directory.path}/1.json').writeAsStringSync('[1,2]');
    File('${directory.path}/2.json').writeAsStringSync('{"name":null}');
    File(
      '${directory.path}/3.json',
    ).writeAsStringSync('{"name":"A","bytes":"%%","faceId":1}');
    await const CompanionFaceSlotsRepositoryImpl().saveDesign(
      slot: 4,
      design: rich(name: 'Fine'),
      bytes: Uint8List.fromList([1]),
      faceId: 5,
    );
    expect((await reloaded()).single?.name, 'Fine');
  });

  test('a record too large to load again is refused', () async {
    final huge = const FaceDesign().copyWith(
      background: FaceBackground(
        fill: FaceFill.photo,
        photo: Uint8List(13 * 1024 * 1024),
      ),
    );
    final result = await const CompanionFaceSlotsRepositoryImpl().saveDesign(
      slot: 1,
      design: huge,
      bytes: Uint8List.fromList([1]),
      faceId: 5,
    );
    expect(result.isLeft(), isTrue);
    expect(await reloaded(), isEmpty);
  });
}
