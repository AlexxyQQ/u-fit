import 'dart:convert';

import '../../domain/entities/face_background.dart';
import '../../domain/entities/face_design.dart';
import '../../domain/entities/face_disc.dart';
import '../../domain/entities/face_hand.dart';
import '../../domain/entities/face_marks.dart';
import '../../domain/entities/face_numbers.dart';
import '../../domain/entities/face_ring.dart';
import '../../domain/entities/face_text.dart';
import '../../domain/entities/face_time.dart';
import '../../domain/enums/face_box.dart';
import '../../domain/enums/face_fill.dart';
import '../../domain/enums/face_font.dart';
import '../../domain/enums/face_gradient_shape.dart';
import '../../domain/enums/face_hand_shape.dart';
import '../../domain/enums/face_info_source.dart';
import '../../domain/enums/face_mark_style.dart';
import '../../domain/enums/face_number_script.dart';
import '../../domain/enums/face_number_set.dart';
import '../../domain/enums/face_ring_look.dart';
import '../../domain/enums/face_ring_source.dart';
import '../../domain/enums/face_time_layout.dart';
import '../../domain/enums/face_weight.dart';

abstract final class FaceDesignCodec {
  static Map<String, Object?> encode({required FaceDesign design}) {
    final background = design.background;
    final disc = design.disc;
    final numbers = design.numbers;
    final time = design.time;
    Map<String, Object?> marks(FaceMarks value) => {
      'style': value.style.name,
      'count': value.count,
      'width': value.width,
      'length': value.length,
      'round': value.round,
      'inset': value.inset,
      'bold': value.bold,
      'rings': value.rings,
      'gap': value.gap,
      'opacity': value.opacity,
      'colour': value.colour,
    };
    Map<String, Object?> text(FaceText value) => {
      'source': value.source.name,
      'text': value.text,
      'unit': value.unit,
      'size': value.size,
      'x': value.x,
      'y': value.y,
      'colour': value.colour,
      'font': value.font.name,
      'weight': value.weight.name,
      'spacing': value.spacing,
      'box': value.box.name,
      'pad': value.pad,
      'boxColour': value.boxColour,
      'line': value.line,
      'lineColour': value.lineColour,
    };
    Map<String, Object?> ring(FaceRing value) => {
      'radius': value.radius,
      'source': value.source.name,
      'look': value.look.name,
      'width': value.width,
      'start': value.start,
      'colour': value.colour,
      'track': value.track,
      'trackColour': value.trackColour,
    };
    Map<String, Object?> hand(FaceHand value) => {
      'shape': value.shape.name,
      'length': value.length,
      'width': value.width,
      'tail': value.tail,
      'round': value.round,
      'hollow': value.hollow,
      'path': value.path,
      'colour': value.colour,
    };
    final photo = background.photo;
    return {
      'name': design.name,
      'background': {
        'fill': background.fill.name,
        'colour': background.colour,
        'endColour': background.endColour,
        'shape': background.shape.name,
        'angle': background.angle,
        'start': background.start,
        'zoom': background.zoom,
        'x': background.x,
        'y': background.y,
        'dim': background.dim,
        if (photo != null) 'photo': base64Encode(photo),
      },
      'disc': {
        'size': disc.size,
        'y': disc.y,
        'colour': disc.colour,
        'line': disc.line,
        'lineColour': disc.lineColour,
      },
      'hourMarks': marks(design.hourMarks),
      'minuteMarks': marks(design.minuteMarks),
      'numbers': {
        'show': numbers.show.name,
        'script': numbers.script.name,
        'size': numbers.size,
        'inset': numbers.inset,
        'turn': numbers.turn,
        'colour': numbers.colour,
        'font': numbers.font.name,
        'weight': numbers.weight.name,
      },
      'time': {
        'layout': time.layout.name,
        'size': time.size,
        'x': time.x,
        'y': time.y,
        'colour': time.colour,
        'font': time.font.name,
        'weight': time.weight.name,
        'spacing': time.spacing,
        'box': time.box.name,
        'pad': time.pad,
        'boxColour': time.boxColour,
        'line': time.line,
        'lineColour': time.lineColour,
      },
      'top': text(design.top),
      'bottom': text(design.bottom),
      'left': text(design.left),
      'right': text(design.right),
      'hourHand': hand(design.hourHand),
      'minHand': hand(design.minHand),
      'secHand': hand(design.secHand),
      'capSize': design.capSize,
      'capColour': design.capColour,
      'ring1': ring(design.ring1),
      'ring2': ring(design.ring2),
    };
  }

  static FaceDesign decode({required Map<String, dynamic> json}) {
    Map<String, dynamic> map(String key) => json[key] as Map<String, dynamic>;
    double number(Object? value) => (value! as num).toDouble();
    final background = map('background');
    final disc = map('disc');
    final numbers = map('numbers');
    final time = map('time');
    FaceMarks marks(Map<String, dynamic> value) => FaceMarks(
      style: FaceMarkStyle.values.byName(value['style'] as String),
      count: value['count'] as int,
      width: number(value['width']),
      length: number(value['length']),
      round: value['round'] as bool,
      inset: number(value['inset']),
      bold: value['bold'] as bool,
      rings: value['rings'] as int,
      gap: number(value['gap']),
      opacity: number(value['opacity']),
      colour: value['colour'] as String,
    );
    FaceText text(Map<String, dynamic> value) => FaceText(
      // Designs saved before sources existed had a show switch and a literal.
      source: value['source'] == null
          ? (value['show'] as bool ? FaceInfoSource.text : FaceInfoSource.none)
          : FaceInfoSource.values.byName(value['source'] as String),
      text: value['text'] as String,
      unit: value['unit'] as bool? ?? true,
      size: number(value['size']),
      x: number(value['x']),
      y: number(value['y']),
      colour: value['colour'] as String,
      font: FaceFont.values.byName(value['font'] as String),
      weight: FaceWeight.values.byName(value['weight'] as String),
      spacing: number(value['spacing']),
      box: FaceBox.values.byName(value['box'] as String),
      pad: number(value['pad']),
      boxColour: value['boxColour'] as String,
      line: number(value['line']),
      lineColour: value['lineColour'] as String,
    );
    FaceRing ring(Map<String, dynamic> value) => FaceRing(
      radius: number(value['radius']),
      source: value['source'] == null
          ? (value['show'] as bool ? FaceRingSource.plain : FaceRingSource.none)
          : FaceRingSource.values.byName(value['source'] as String),
      look: FaceRingLook.values.byName(value['look'] as String),
      width: number(value['width']),
      start: number(value['start']),
      colour: value['colour'] as String,
      track: value['track'] as bool,
      trackColour: value['trackColour'] as String,
    );
    // Designs saved before hands existed had none, so keep them bare.
    FaceHand hand(String key, FaceHand fallback) {
      final value = json[key] as Map<String, dynamic>?;
      return value == null
          ? fallback.copyWith(shape: FaceHandShape.none)
          : FaceHand(
              shape: FaceHandShape.values.byName(value['shape'] as String),
              length: number(value['length']),
              width: number(value['width']),
              tail: number(value['tail']),
              round: number(value['round']),
              hollow: value['hollow'] as bool,
              path: value['path'] as bool,
              colour: value['colour'] as String,
            );
    }

    const defaults = FaceDesign();
    final photo = background['photo'] as String?;
    return FaceDesign(
      name: json['name'] as String,
      background: FaceBackground(
        fill: FaceFill.values.byName(background['fill'] as String),
        colour: background['colour'] as String,
        endColour: background['endColour'] as String,
        shape: FaceGradientShape.values.byName(background['shape'] as String),
        angle: number(background['angle']),
        start: number(background['start']),
        zoom: number(background['zoom']),
        x: number(background['x']),
        y: number(background['y']),
        dim: number(background['dim']),
        photo: photo == null ? null : base64Decode(photo),
      ),
      disc: FaceDisc(
        size: number(disc['size']),
        y: number(disc['y']),
        colour: disc['colour'] as String,
        line: number(disc['line']),
        lineColour: disc['lineColour'] as String,
      ),
      hourMarks: marks(map('hourMarks')),
      minuteMarks: marks(map('minuteMarks')),
      numbers: FaceNumbers(
        show: FaceNumberSet.values.byName(numbers['show'] as String),
        script: FaceNumberScript.values.byName(numbers['script'] as String),
        size: number(numbers['size']),
        inset: number(numbers['inset']),
        turn: numbers['turn'] as bool,
        colour: numbers['colour'] as String,
        font: FaceFont.values.byName(numbers['font'] as String),
        weight: FaceWeight.values.byName(numbers['weight'] as String),
      ),
      time: FaceTime(
        layout: FaceTimeLayout.values.byName(time['layout'] as String),
        size: number(time['size']),
        x: number(time['x']),
        y: number(time['y']),
        colour: time['colour'] as String,
        font: FaceFont.values.byName(time['font'] as String),
        weight: FaceWeight.values.byName(time['weight'] as String),
        spacing: number(time['spacing']),
        box: FaceBox.values.byName(time['box'] as String),
        pad: number(time['pad']),
        boxColour: time['boxColour'] as String,
        line: number(time['line']),
        lineColour: time['lineColour'] as String,
      ),
      top: text(map('top')),
      bottom: text(map('bottom')),
      left: text(map('left')),
      right: text(map('right')),
      hourHand: hand('hourHand', defaults.hourHand),
      minHand: hand('minHand', defaults.minHand),
      secHand: hand('secHand', defaults.secHand),
      capSize: json.containsKey('capSize') ? number(json['capSize']) : 0,
      capColour: json['capColour'] as String? ?? defaults.capColour,
      ring1: ring(map('ring1')),
      ring2: ring(map('ring2')),
    );
  }
}
