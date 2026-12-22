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
import '../../domain/enums/face_weight.dart';

abstract final class DigitalFaceTemplates {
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
  static const FaceRing _noRing = FaceRing(radius: 84);

  static const List<FaceTemplate> all = [
    FaceTemplate(
      id: 'digitalStack',
      category: FaceTemplateCategory.digital,
      design: FaceDesign(
        name: 'Stack',
        background: FaceBackground(colour: '#07080b'),
        hourHand: _noHand,
        minHand: _noHand,
        secHand: _noHand,
        capSize: 0,
        hourMarks: _noMarks,
        time: FaceTime(
          layout: FaceTimeLayout.stacked,
          size: 52,
          y: 2,
          font: FaceFont.display,
          spacing: 2,
        ),
        top: FaceText(source: FaceInfoSource.date, y: -74, font: FaceFont.sans),
        bottom: FaceText(
          source: FaceInfoSource.steps,
          y: 74,
          size: 11,
          colour: '#8b909c',
          font: FaceFont.sans,
          weight: FaceWeight.medium,
        ),
        ring1: FaceRing(radius: 92, source: FaceRingSource.battery, width: 3),
        ring2: _noRing,
      ),
    ),
    FaceTemplate(
      id: 'digitalDashboard',
      category: FaceTemplateCategory.digital,
      design: FaceDesign(
        name: 'Dashboard',
        background: FaceBackground(
          fill: FaceFill.gradient,
          colour: '#111a33',
          endColour: '#05070f',
        ),
        hourHand: _noHand,
        minHand: _noHand,
        secHand: _noHand,
        capSize: 0,
        hourMarks: _noMarks,
        time: FaceTime(
          y: -34,
          size: 30,
          font: FaceFont.sans,
          weight: FaceWeight.medium,
        ),
        top: FaceText(
          source: FaceInfoSource.date,
          y: -70,
          colour: '#7f8db5',
          font: FaceFont.sans,
        ),
        bottom: FaceText(
          source: FaceInfoSource.steps,
          y: 72,
          size: 11,
          font: FaceFont.sans,
          box: FaceBox.pill,
          pad: 6,
          boxColour: '#16203d',
          line: 1,
        ),
        left: FaceText(
          source: FaceInfoSource.heart,
          x: -40,
          y: 22,
          unit: false,
          size: 17,
          colour: '#ff6b7a',
          font: FaceFont.sans,
          box: FaceBox.round,
          pad: 14,
          boxColour: '#16203d',
          line: 2,
          lineColour: '#ff6b7a',
        ),
        right: FaceText(
          source: FaceInfoSource.calories,
          x: 40,
          y: 22,
          unit: false,
          size: 17,
          colour: '#ffb454',
          font: FaceFont.sans,
          box: FaceBox.round,
          pad: 9,
          boxColour: '#16203d',
          line: 2,
          lineColour: '#ffb454',
        ),
        ring2: _noRing,
      ),
    ),
    FaceTemplate(
      id: 'digitalRetro',
      category: FaceTemplateCategory.digital,
      design: FaceDesign(
        name: 'Retro',
        background: FaceBackground(
          fill: FaceFill.gradient,
          colour: '#2b1503',
          endColour: '#060301',
          shape: FaceGradientShape.radial,
        ),
        hourHand: _noHand,
        minHand: _noHand,
        secHand: _noHand,
        capSize: 0,
        hourMarks: _noMarks,
        time: FaceTime(
          size: 30,
          colour: '#ffb21e',
          spacing: 2,
          box: FaceBox.pill,
          pad: 10,
          boxColour: '#150a02',
          line: 1.5,
          lineColour: '#ffb21e',
        ),
        top: FaceText(
          source: FaceInfoSource.date,
          y: -40,
          size: 14,
          colour: '#ff8a1e',
        ),
        bottom: FaceText(
          source: FaceInfoSource.steps,
          y: 40,
          size: 14,
          colour: '#ff8a1e',
        ),
        ring1: FaceRing(
          radius: 90,
          source: FaceRingSource.plain,
          look: FaceRingLook.dashed,
          width: 2.5,
          colour: '#ff8a1e',
          track: false,
        ),
        ring2: _noRing,
      ),
    ),
    FaceTemplate(
      id: 'digitalSport',
      category: FaceTemplateCategory.digital,
      design: FaceDesign(
        name: 'Sport',
        background: FaceBackground(colour: '#050607'),
        hourHand: _noHand,
        minHand: _noHand,
        secHand: _noHand,
        capSize: 0,
        hourMarks: _noMarks,
        time: FaceTime(y: -12, font: FaceFont.sans),
        top: FaceText(
          source: FaceInfoSource.date,
          y: -50,
          colour: '#9aa0ac',
          font: FaceFont.sans,
        ),
        bottom: FaceText(
          source: FaceInfoSource.steps,
          y: 22,
          size: 15,
          font: FaceFont.sans,
        ),
        left: FaceText(
          source: FaceInfoSource.distance,
          x: -29,
          y: 42,
          size: 11,
          colour: '#e6e8ee',
          font: FaceFont.sans,
        ),
        right: FaceText(
          source: FaceInfoSource.heart,
          x: 29,
          y: 42,
          size: 11,
          colour: '#ff5d6c',
          font: FaceFont.sans,
        ),
        ring1: FaceRing(radius: 89, source: FaceRingSource.steps, width: 7),
        ring2: FaceRing(
          radius: 77,
          source: FaceRingSource.calories,
          width: 7,
          colour: '#ff7a3d',
        ),
      ),
    ),
    FaceTemplate(
      id: 'digitalSunset',
      category: FaceTemplateCategory.digital,
      design: FaceDesign(
        name: 'Sunset',
        background: FaceBackground(
          fill: FaceFill.gradient,
          colour: '#16093a',
          endColour: '#ff6a3d',
          start: 30,
        ),
        disc: FaceDisc(size: 50, colour: '#ffc36b'),
        hourHand: _noHand,
        minHand: _noHand,
        secHand: _noHand,
        capSize: 0,
        hourMarks: _noMarks,
        time: FaceTime(size: 25, colour: '#2a0d3a', font: FaceFont.display),
        top: FaceText(
          source: FaceInfoSource.date,
          y: -75,
          size: 13,
          colour: '#ffe9cf',
          font: FaceFont.display,
        ),
        bottom: FaceText(
          source: FaceInfoSource.steps,
          y: 75,
          size: 13,
          colour: '#fff1dc',
          font: FaceFont.display,
        ),
        ring1: FaceRing(
          radius: 59,
          source: FaceRingSource.plain,
          width: 1,
          colour: '#ffc36b',
          track: false,
        ),
        ring2: _noRing,
      ),
    ),
  ];
}
