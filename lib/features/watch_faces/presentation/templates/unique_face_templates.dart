import '../../domain/entities/face_background.dart';
import '../../domain/entities/face_design.dart';
import '../../domain/entities/face_disc.dart';
import '../../domain/entities/face_hand.dart';
import '../../domain/entities/face_marks.dart';
import '../../domain/entities/face_ring.dart';
import '../../domain/entities/face_template.dart';
import '../../domain/entities/face_text.dart';
import '../../domain/entities/face_time.dart';
import '../../domain/enums/face_box.dart';
import '../../domain/enums/face_fill.dart';
import '../../domain/enums/face_font.dart';
import '../../domain/enums/face_gradient_shape.dart';
import '../../domain/enums/face_hand_shape.dart';
import '../../domain/enums/face_info_source.dart';
import '../../domain/enums/face_mark_style.dart';
import '../../domain/enums/face_ring_look.dart';
import '../../domain/enums/face_ring_source.dart';
import '../../domain/enums/face_template_category.dart';
import '../../domain/enums/face_time_layout.dart';

/// Hybrids and artistic faces. Every part a face does not use is switched off
/// explicitly because [FaceDesign] defaults to hands, a cap and two info slots.
abstract final class UniqueFaceTemplates {
  static const FaceHand _noHand = FaceHand(
    shape: FaceHandShape.none,
    length: 44,
    width: 7,
  );
  static const FaceMarks _noMarks = FaceMarks(
    style: FaceMarkStyle.none,
    count: 12,
    width: 2,
    length: 10,
  );
  static const FaceText _noText = FaceText();

  static const List<FaceTemplate> all = [
    _orbit,
    _eclipse,
    _gauge,
    _pulse,
    _matrix,
  ];

  // Hours and minutes are numbered discs circling their own paths, so the
  // time reads from the hands alone and the centre is left for the date.
  static const FaceTemplate _orbit = FaceTemplate(
    id: 'uniqueOrbit',
    category: FaceTemplateCategory.unique,
    design: FaceDesign(
      name: 'Orbit',
      background: FaceBackground(colour: '#050507'),
      hourMarks: _noMarks,
      minuteMarks: FaceMarks(
        style: FaceMarkStyle.dots,
        count: 60,
        width: 1.6,
        length: 0,
        inset: 3,
        opacity: 35,
      ),
      time: FaceTime(layout: FaceTimeLayout.hidden),
      top: _noText,
      bottom: FaceText(
        source: FaceInfoSource.date,
        size: 11,
        colour: '#8e8e93',
        font: FaceFont.sans,
      ),
      hourHand: FaceHand(
        shape: FaceHandShape.number,
        length: 36,
        width: 28,
        path: true,
        colour: 'accent',
      ),
      minHand: FaceHand(
        shape: FaceHandShape.number,
        length: 62,
        width: 28,
        path: true,
        colour: '#ff5d8f',
      ),
      secHand: FaceHand(
        shape: FaceHandShape.dot,
        length: 85,
        width: 8,
        path: true,
        colour: '#10d48e',
      ),
      capSize: 0,
    ),
  );

  // A dark moon over a glowing corona; the battery rides the moon's rim.
  static const FaceTemplate _eclipse = FaceTemplate(
    id: 'uniqueEclipse',
    category: FaceTemplateCategory.unique,
    design: FaceDesign(
      name: 'Eclipse',
      background: FaceBackground(
        fill: FaceFill.gradient,
        shape: FaceGradientShape.radial,
        colour: 'accent',
        endColour: '#030305',
        start: 45,
      ),
      disc: FaceDisc(
        size: 52,
        colour: '#030305',
        line: 1.2,
        lineColour: '#ffffff',
      ),
      hourMarks: _noMarks,
      time: FaceTime(size: 22, y: -2, font: FaceFont.display),
      top: FaceText(
        source: FaceInfoSource.date,
        y: -24,
        size: 10,
        font: FaceFont.sans,
      ),
      bottom: FaceText(
        source: FaceInfoSource.steps,
        y: 20,
        size: 10,
        font: FaceFont.sans,
        colour: '#8e8e93',
      ),
      hourHand: _noHand,
      minHand: _noHand,
      secHand: _noHand,
      capSize: 0,
      ring1: FaceRing(
        radius: 58,
        source: FaceRingSource.battery,
        width: 3,
        colour: '#ffffff',
      ),
    ),
  );

  static const FaceTemplate _gauge = FaceTemplate(
    id: 'uniqueGauge',
    category: FaceTemplateCategory.unique,
    design: FaceDesign(
      name: 'Gauge',
      background: FaceBackground(colour: '#0a0d14'),
      hourMarks: _noMarks,
      time: FaceTime(size: 30, y: -12, font: FaceFont.display),
      top: FaceText(
        source: FaceInfoSource.date,
        y: -40,
        size: 10,
        colour: '#8a93a6',
        font: FaceFont.sans,
      ),
      bottom: FaceText(
        source: FaceInfoSource.battery,
        y: 44,
        size: 11,
        colour: '#7dffb0',
        font: FaceFont.sans,
      ),
      left: FaceText(
        source: FaceInfoSource.steps,
        y: 16,
        size: 11,
        colour: '#ff6a3d',
        font: FaceFont.sans,
      ),
      right: FaceText(
        source: FaceInfoSource.calories,
        y: 29,
        size: 11,
        colour: '#2fd6ff',
        font: FaceFont.sans,
      ),
      hourHand: _noHand,
      minHand: _noHand,
      secHand: _noHand,
      capSize: 0,
      ring1: FaceRing(
        radius: 89,
        source: FaceRingSource.steps,
        width: 7,
        colour: '#ff6a3d',
      ),
      ring2: FaceRing(
        radius: 77,
        source: FaceRingSource.calories,
        width: 7,
        colour: '#2fd6ff',
      ),
    ),
  );

  static const FaceTemplate _pulse = FaceTemplate(
    id: 'uniquePulse',
    category: FaceTemplateCategory.unique,
    design: FaceDesign(
      name: 'Pulse',
      background: FaceBackground(
        fill: FaceFill.gradient,
        shape: FaceGradientShape.radial,
        colour: '#3a0614',
        endColour: '#0a0204',
      ),
      hourMarks: _noMarks,
      time: FaceTime(size: 16, y: -46, colour: '#ffd1da'),
      top: FaceText(
        source: FaceInfoSource.heart,
        y: -4,
        size: 32,
        colour: '#ff4d6d',
        font: FaceFont.display,
      ),
      bottom: _noText,
      left: FaceText(
        source: FaceInfoSource.steps,
        x: -32,
        y: 40,
        size: 10,
        unit: false,
        colour: '#ffd1da',
        box: FaceBox.round,
        boxColour: '#1c0710',
        line: 1.5,
        lineColour: '#ff4d6d',
      ),
      right: FaceText(
        source: FaceInfoSource.battery,
        x: 32,
        y: 40,
        size: 10,
        unit: false,
        colour: '#ffd1da',
        box: FaceBox.round,
        boxColour: '#1c0710',
        line: 1.5,
        lineColour: '#ff9f43',
      ),
      hourHand: _noHand,
      minHand: _noHand,
      secHand: _noHand,
      capSize: 0,
      ring1: FaceRing(
        radius: 92,
        source: FaceRingSource.plain,
        width: 1.5,
        colour: '#5a0f24',
        track: false,
      ),
      ring2: FaceRing(
        radius: 80,
        source: FaceRingSource.plain,
        look: FaceRingLook.dashed,
        width: 1.5,
        colour: '#3a0a18',
        track: false,
      ),
    ),
  );

  static const FaceTemplate _matrix = FaceTemplate(
    id: 'uniqueMatrix',
    category: FaceTemplateCategory.unique,
    design: FaceDesign(
      name: 'Matrix',
      background: FaceBackground(colour: '#000000'),
      hourMarks: FaceMarks(
        style: FaceMarkStyle.dots,
        count: 12,
        width: 4,
        length: 0,
        inset: 20,
        bold: true,
        rings: 2,
        gap: 9,
        colour: '#4b5163',
      ),
      minuteMarks: FaceMarks(
        style: FaceMarkStyle.dots,
        count: 60,
        width: 2,
        length: 0,
        inset: 6,
        opacity: 45,
        colour: '#8e8e93',
      ),
      time: FaceTime(
        layout: FaceTimeLayout.stacked,
        size: 38,
        colour: 'accent',
      ),
      top: FaceText(
        source: FaceInfoSource.date,
        y: -52,
        size: 10,
        colour: '#8e8e93',
      ),
      bottom: FaceText(
        source: FaceInfoSource.steps,
        y: 52,
        size: 10,
        unit: false,
        colour: '#8e8e93',
      ),
      hourHand: _noHand,
      minHand: _noHand,
      secHand: FaceHand(
        shape: FaceHandShape.dot,
        length: 92,
        width: 5,
        colour: 'accent',
      ),
      capSize: 0,
    ),
  );
}
