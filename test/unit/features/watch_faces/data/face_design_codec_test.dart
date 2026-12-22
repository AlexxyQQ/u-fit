import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:ultima_companion/features/watch_faces/data/codecs/face_design_codec.dart';
import 'package:ultima_companion/features/watch_faces/domain/entities/face_design.dart';
import 'package:ultima_companion/features/watch_faces/domain/entities/face_time.dart';
import 'package:ultima_companion/features/watch_faces/domain/enums/face_hand_shape.dart';
import 'package:ultima_companion/features/watch_faces/domain/enums/face_info_source.dart';
import 'package:ultima_companion/features/watch_faces/domain/enums/face_ring_source.dart';
import 'package:ultima_companion/features/watch_faces/domain/enums/face_time_layout.dart';

void main() {
  Map<String, dynamic> through(Map<String, Object?> json) =>
      jsonDecode(jsonEncode(json)) as Map<String, dynamic>;

  test('a new design survives encode and decode', () {
    final design = const FaceDesign().copyWith(
      top: const FaceDesign().top.copyWith(
        source: FaceInfoSource.distance,
        unit: false,
      ),
      ring1: const FaceDesign().ring1.copyWith(source: FaceRingSource.steps),
      minHand: const FaceDesign().minHand.copyWith(
        shape: FaceHandShape.number,
        hollow: true,
        path: true,
        colour: '#10d48e',
      ),
      capSize: 9,
      capColour: '#ffffff',
    );
    final json = through(FaceDesignCodec.encode(design: design));
    expect(FaceDesignCodec.decode(json: json), design);
  });

  test('a hidden time survives encode and decode', () {
    final design = const FaceDesign().copyWith(
      time: const FaceTime(layout: FaceTimeLayout.hidden),
    );
    final json = through(FaceDesignCodec.encode(design: design));
    expect(
      FaceDesignCodec.decode(json: json).time.layout,
      FaceTimeLayout.hidden,
    );
  });

  test('a design saved before sources and hands still opens', () {
    final old = through(FaceDesignCodec.encode(design: const FaceDesign()))
      ..remove('hourHand')
      ..remove('minHand')
      ..remove('secHand')
      ..remove('capSize')
      ..remove('capColour');
    for (final key in ['top', 'bottom', 'left', 'right']) {
      (old[key] as Map<String, dynamic>)
        ..remove('source')
        ..remove('unit')
        ..['show'] = key == 'top';
    }
    for (final key in ['ring1', 'ring2']) {
      (old[key] as Map<String, dynamic>)
        ..remove('source')
        ..['show'] = key == 'ring2';
    }

    final design = FaceDesignCodec.decode(json: old);

    expect(design.top.source, FaceInfoSource.text);
    expect(design.bottom.source, FaceInfoSource.none);
    expect(design.top.unit, isTrue);
    expect(design.ring1.source, FaceRingSource.none);
    expect(design.ring2.source, FaceRingSource.plain);
    expect(design.hourHand.shape, FaceHandShape.none);
    expect(design.secHand.shape, FaceHandShape.none);
    expect(design.capSize, 0);
  });
}
