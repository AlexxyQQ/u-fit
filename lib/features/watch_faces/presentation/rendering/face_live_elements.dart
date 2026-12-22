import 'dart:math';

import 'package:flutter/material.dart';

import '../../../../core/services/watch_link/domain/entities/face_digit_font.dart';
import '../../../../core/services/watch_link/domain/entities/face_live_element.dart';
import '../../../../core/services/watch_link/domain/entities/face_sprite.dart';
import '../../../../core/services/watch_link/domain/enums/face_digit_alignment.dart';
import '../../../../core/services/watch_link/domain/enums/face_live_kind.dart';
import '../../domain/entities/face_design.dart';
import '../../domain/entities/face_live_data.dart';
import '../../domain/entities/face_ring.dart';
import '../../domain/entities/face_text.dart';
import '../../domain/enums/face_box.dart';
import '../../domain/enums/face_hand_shape.dart';
import '../../domain/enums/face_info_source.dart';
import '../../domain/enums/face_ring_source.dart';
import '../enums/face_info_source_live.dart';
import '../enums/face_live_part.dart';
import 'face_design_painter.dart';
import 'face_digit_layout.dart';
import 'face_live_sprites.dart';

/// Text the phone paints into the background beside a live number.
typedef FaceBakedLabel = ({String text, Offset at, TextStyle style});

/// What the watch draws live for a design, and the labels that go with it.
class FaceLiveElements {
  const FaceLiveElements({required this.elements, required this.labels});

  static const double _unit = FaceDigitLayout.unit;
  static const int _side = FaceDigitLayout.side;
  static const int _progressSteps = 10;
  static const List<String> _days = [
    'SUN',
    'MON',
    'TUE',
    'WED',
    'THU',
    'FRI',
    'SAT',
  ];
  static const List<String> _months = [
    'JAN',
    'FEB',
    'MAR',
    'APR',
    'MAY',
    'JUN',
    'JUL',
    'AUG',
    'SEP',
    'OCT',
    'NOV',
    'DEC',
  ];

  final List<FaceLiveElement> elements;
  final List<FaceBakedLabel> labels;

  /// The design to paint into the background: slots whose source the watch
  /// cannot draw keep their sample text, and a live number keeps its box.
  static FaceDesign backgroundOf({required FaceDesign design}) {
    FaceText bake(FaceText slot) {
      final source = slot.source;
      if (!source.isLive) {
        return slot;
      }
      if (!source.isNative) {
        final sample = FaceLiveData.sample;
        final value = switch (source) {
          FaceInfoSource.sleep =>
            '${sample.sleepMinutes ~/ 60}:${(sample.sleepMinutes % 60).toString().padLeft(2, '0')}',
          _ => '${sample.temperatureC}°C',
        };
        final unit = source == FaceInfoSource.weather
            ? ' ${sample.weather}'
            : source.unitText;
        return slot.copyWith(
          source: FaceInfoSource.text,
          text: slot.unit ? '$value$unit' : value,
        );
      }
      if (slot.box == FaceBox.none) {
        return slot;
      }
      // Text in the box colour sizes the box and stays invisible on it.
      final digits = '0' * (source.isCalendar ? 2 : source.maxDigits);
      final unit = slot.unit && source.hasUnit ? source.unitText : '';
      return slot.copyWith(
        source: FaceInfoSource.text,
        text: switch (source) {
          FaceInfoSource.date => 'MON $digits',
          FaceInfoSource.month => '$digits MON',
          _ => '$digits$unit',
        },
        colour: slot.boxColour,
      );
    }

    return design.copyWith(
      top: bake(design.top),
      bottom: bake(design.bottom),
      left: bake(design.left),
      right: bake(design.right),
    );
  }

  /// Shrinks any watch-drawn slot whose reserved width would overrun the
  /// face, the way the time shrinks, so every record stays on the dial.
  static FaceDesign fitted({required FaceDesign design}) {
    FaceText fit(FaceText slot) {
      if (!slot.source.isLive || !slot.source.isNative) {
        return slot;
      }
      var size = slot.size;
      while (size > 1 && _span(slot: slot.copyWith(size: size)) > _side) {
        size *= 0.95;
      }
      return slot.copyWith(size: size);
    }

    return design.copyWith(
      top: fit(design.top),
      bottom: fit(design.bottom),
      left: fit(design.left),
      right: fit(design.right),
    );
  }

  /// Width in face pixels of everything the watch draws for [slot].
  static int _span({required FaceText slot}) {
    final source = slot.source;
    final style = FaceDigitLayout.textStyle(
      font: slot.font,
      weight: slot.weight,
      size: slot.size * _unit,
      colour: Colors.white,
    );
    int cell(String text) => FaceLiveSprites.cell(
      value: FaceLiveSprites.measure(text: text, style: style),
    );
    final digit = [for (var i = 0; i < 10; i++) cell('$i')].reduce(max);
    if (source.numberKind != null) {
      final dot = source.numberKind == FaceLiveKind.distance ? cell('.') : 0;
      final unit = slot.unit && source.hasUnit ? cell(source.unitText) : 0;
      return source.maxDigits * digit + dot + unit;
    }
    final names = source == FaceInfoSource.date ? _days : _months;
    return names.map(cell).reduce(max) + cell(' ') + 2 * digit;
  }

  static Future<FaceLiveElements> of({
    required FaceDesign design,
    required Color accent,
  }) async {
    final painter = FaceDesignPainter(design: design, accent: accent);
    final parts = FaceDesignPainter.liveParts(design: design);
    final elements = <FaceLiveElement>[];
    final labels = <FaceBakedLabel>[];
    final fonts = <String, FaceDigitFont>{};

    Future<FaceDigitFont> fontOf(TextStyle style) async =>
        fonts['${style.fontFamily}${style.fontSize}${style.fontVariations}'
            '${style.color}'] ??= await FaceLiveSprites.font(
          style: style,
        );

    for (final (part, ring) in [
      (FaceLivePart.ring1, design.ring1),
      (FaceLivePart.ring2, design.ring2),
    ]) {
      final kind = _progressKind(ring);
      if (kind == null || !parts.contains(part)) {
        continue;
      }
      final half = FaceLiveSprites.ringHalf(ring: ring);
      elements.add(
        FaceLiveElement(
          kind: kind,
          positions: [Point(233 - half, 233 - half)],
          sprites: [
            for (var step = 0; step <= _progressSteps; step++)
              await FaceLiveSprites.progress(
                ring: ring,
                colour: painter.colourOf(value: ring.colour),
                share: step / _progressSteps,
              ),
          ],
        ),
      );
    }

    for (final (part, slot) in [
      (FaceLivePart.top, design.top),
      (FaceLivePart.bottom, design.bottom),
      (FaceLivePart.left, design.left),
      (FaceLivePart.right, design.right),
    ]) {
      if (parts.contains(part) && slot.source.isNative) {
        await _slot(
          slot: slot,
          style: FaceDigitLayout.textStyle(
            font: slot.font,
            weight: slot.weight,
            size: slot.size * _unit,
            colour: painter.colourOf(value: slot.colour),
          ),
          fontOf: fontOf,
          elements: elements,
          labels: labels,
        );
      }
    }

    for (final (part, kind, hand) in [
      (FaceLivePart.hourHand, FaceLiveKind.hourHand, design.hourHand),
      (FaceLivePart.minHand, FaceLiveKind.minuteHand, design.minHand),
      (FaceLivePart.secHand, FaceLiveKind.secondHand, design.secHand),
    ]) {
      if (parts.contains(part) && hand.shape != FaceHandShape.none) {
        final art = await FaceLiveSprites.hand(
          hand: hand,
          colour: painter.colourOf(value: hand.colour),
        );
        elements.add(
          FaceLiveElement(
            kind: kind,
            positions: [art.at],
            sprites: [art.sprite],
          ),
        );
      }
    }
    if (parts.contains(FaceLivePart.cap)) {
      final art = await FaceLiveSprites.hub(
        radius: design.capSize,
        colour: painter.colourOf(value: design.capColour),
      );
      elements.add(
        FaceLiveElement(
          kind: FaceLiveKind.hub,
          positions: [art.at],
          sprites: [art.sprite],
        ),
      );
    }
    return FaceLiveElements(elements: elements, labels: labels);
  }

  static FaceLiveKind? _progressKind(FaceRing ring) => switch (ring.source) {
    FaceRingSource.steps => FaceLiveKind.stepsProgress,
    FaceRingSource.calories => FaceLiveKind.caloriesProgress,
    FaceRingSource.battery => FaceLiveKind.batteryProgress,
    _ => null,
  };

  static Future<void> _slot({
    required FaceText slot,
    required TextStyle style,
    required Future<FaceDigitFont> Function(TextStyle style) fontOf,
    required List<FaceLiveElement> elements,
    required List<FaceBakedLabel> labels,
  }) async {
    final source = slot.source;
    final font = await fontOf(style);
    final cell = font.glyphs.first;
    final centre = Offset(233 + slot.x * _unit, 233 + slot.y * _unit);
    final top = (centre.dy - cell.height / 2)
        .round()
        .clamp(0, max(0, _side - cell.height))
        .toInt();
    int leftOf(int total) =>
        (centre.dx - total / 2).round().clamp(0, max(0, _side - total)).toInt();

    final kind = source.numberKind;
    if (kind != null) {
      final dot = kind == FaceLiveKind.distance
          ? await FaceLiveSprites.glyph(
              text: '.',
              width: FaceLiveSprites.cell(
                value: FaceLiveSprites.measure(text: '.', style: style),
              ),
              height: cell.height,
              style: style,
            )
          : null;
      final reserved = source.maxDigits * cell.width + (dot?.width ?? 0);
      final unit = slot.unit && source.hasUnit ? source.unitText : '';
      final unitWidth = unit.isEmpty
          ? 0
          : FaceLiveSprites.cell(
              value: FaceLiveSprites.measure(text: unit, style: style),
            );
      final left = leftOf(reserved + unitWidth);
      elements.add(
        FaceLiveElement(
          kind: kind,
          positions: [Point(unit.isEmpty ? left + reserved ~/ 2 : left, top)],
          font: font,
          alignment: unit.isEmpty
              ? FaceDigitAlignment.center
              : FaceDigitAlignment.left,
          accessory: dot,
        ),
      );
      if (unit.isNotEmpty) {
        labels.add((
          text: unit,
          at: Offset((left + reserved).toDouble(), top.toDouble()),
          style: style,
        ));
      }
      return;
    }

    final names = source == FaceInfoSource.date ? _days : _months;
    final nameWidth = FaceLiveSprites.cell(
      value: names
          .map((name) => FaceLiveSprites.measure(text: name, style: style))
          .reduce(max),
    );
    final space = FaceLiveSprites.cell(
      value: FaceLiveSprites.measure(text: ' ', style: style),
    );
    final left = leftOf(nameWidth + space + 2 * cell.width);
    final nameFirst = source == FaceInfoSource.date;
    final nameLeft = nameFirst ? left : left + 2 * cell.width + space;
    final dayLeft = nameFirst ? left + nameWidth + space : left;
    final sprites = <FaceSprite>[
      for (final name in names)
        await FaceLiveSprites.glyph(
          text: name,
          width: nameWidth,
          height: cell.height,
          style: style,
        ),
    ];
    final day = FaceLiveElement(
      kind: FaceLiveKind.dayOfMonth,
      positions: [Point(dayLeft, top), Point(dayLeft + cell.width, top)],
      font: font,
    );
    final name = FaceLiveElement(
      kind: nameFirst ? FaceLiveKind.weekday : FaceLiveKind.monthName,
      positions: [Point(nameLeft, top)],
      sprites: sprites,
    );
    elements.addAll(nameFirst ? [name, day] : [day, name]);
  }
}
