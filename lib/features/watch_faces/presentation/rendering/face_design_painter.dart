import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../domain/entities/face_design.dart';
import '../../domain/entities/face_hand.dart';
import '../../domain/entities/face_live_data.dart';
import '../../domain/entities/face_marks.dart';
import '../../domain/entities/face_ring.dart';
import '../../domain/entities/face_text.dart';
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
import '../enums/face_live_part.dart';
import 'face_digit_layout.dart';

class FaceDesignPainter extends CustomPainter {
  const FaceDesignPainter({
    required this.design,
    required this.accent,
    this.photo,
    this.digits = true,
    this.live,
  });

  static const List<String> _days = [
    'MON',
    'TUE',
    'WED',
    'THU',
    'FRI',
    'SAT',
    'SUN',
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

  /// The parts of [design] that change on the wrist. The pass painted with
  /// `digits: false` leaves exactly these out (rings keep their track, hand
  /// paths stay), so the renderer can ask which ones the watch must draw live.
  static Set<FaceLivePart> liveParts({required FaceDesign design}) {
    final hands = {
      FaceLivePart.hourHand: design.hourHand,
      FaceLivePart.minHand: design.minHand,
      FaceLivePart.secHand: design.secHand,
    }..removeWhere((_, hand) => hand.shape == FaceHandShape.none);
    return {
      FaceLivePart.time,
      ...hands.keys,
      // The cap sits over the hands, so it cannot be baked beneath them.
      if (hands.isNotEmpty && design.capSize > 0) FaceLivePart.cap,
      if (design.top.source.isLive) FaceLivePart.top,
      if (design.bottom.source.isLive) FaceLivePart.bottom,
      if (design.left.source.isLive) FaceLivePart.left,
      if (design.right.source.isLive) FaceLivePart.right,
      if (design.ring1.source.isLive) FaceLivePart.ring1,
      if (design.ring2.source.isLive) FaceLivePart.ring2,
    };
  }

  static const Color _ink = Color(0xff1f2024);
  static const Color _paper = Color(0xfff3f4f6);
  static const double _unit = FaceDigitLayout.unit;
  static const Offset _centre = Offset(233, 233);

  final FaceDesign design;
  final Color accent;
  final ui.Image? photo;

  /// False paints only what is baked into the watch background; see [liveParts].
  final bool digits;

  /// Null falls back to [FaceLiveData.sample]; the preview passes real readings.
  final FaceLiveData? live;

  Color colourOf({required String value}) {
    if (value == 'auto') {
      final background = design.background;
      final ground = switch (background.fill) {
        FaceFill.photo => '#000000',
        FaceFill.gradient => background.endColour,
        FaceFill.solid => background.colour,
      };
      final under = ground == 'auto' ? Colors.black : colourOf(value: ground);
      final light = 0.299 * under.r + 0.587 * under.g + 0.114 * under.b;
      return light * 255 > 150 ? _ink : _paper;
    }
    final hex = value.startsWith('#') && value.length == 7
        ? int.tryParse(value.substring(1), radix: 16)
        : null;
    return hex == null ? accent : Color(0xff000000 | hex);
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.shortestSide / FaceDigitLayout.side)
      ..clipPath(
        Path()..addOval(Rect.fromCircle(center: _centre, radius: 233)),
      );
    _background(canvas);
    _disc(canvas);
    final data = live ?? FaceLiveData.sample;
    final liveNow = digits ? null : liveParts(design: design);
    bool baked(FaceLivePart part) => liveNow == null || !liveNow.contains(part);
    _ring(
      canvas,
      design.ring1,
      data: data,
      bakedOnly: !baked(FaceLivePart.ring1),
    );
    _ring(
      canvas,
      design.ring2,
      data: data,
      bakedOnly: !baked(FaceLivePart.ring2),
    );
    _marks(canvas, design.minuteMarks);
    _marks(canvas, design.hourMarks);
    _numbers(canvas);
    for (final (part, slot) in [
      (FaceLivePart.top, design.top),
      (FaceLivePart.bottom, design.bottom),
      (FaceLivePart.left, design.left),
      (FaceLivePart.right, design.right),
    ]) {
      if (baked(part)) {
        _slot(canvas, slot, data: data);
      }
    }
    _time(canvas, data: data);
    final hands = [
      (design.hourHand, (data.now.hour % 12) * 30 + data.now.minute / 2),
      (design.minHand, data.now.minute * 6.0),
      (design.secHand, data.now.second * 6.0),
    ];
    for (final (hand, _) in hands) {
      if (hand.path && hand.shape != FaceHandShape.none) {
        _path(canvas, hand);
      }
    }
    if (digits) {
      _hand(
        canvas,
        design.hourHand,
        degrees: hands[0].$2,
        label: _pad(data.now.hour),
      );
      _hand(
        canvas,
        design.minHand,
        degrees: hands[1].$2,
        label: _pad(data.now.minute),
      );
      _hand(
        canvas,
        design.secHand,
        degrees: hands[2].$2,
        label: _pad(data.now.second),
      );
      if (design.capSize > 0) {
        canvas.drawCircle(
          _centre,
          design.capSize * _unit,
          Paint()..color = colourOf(value: design.capColour),
        );
      }
    }
    canvas.restore();
  }

  void _background(Canvas canvas) {
    final background = design.background;
    final whole = Rect.fromCircle(center: _centre, radius: 233);
    final image = photo;
    if (background.fill == FaceFill.photo) {
      canvas.drawRect(whole, Paint()..color = Colors.black);
      if (image == null) {
        return;
      }
      final crop = min(image.width, image.height).toDouble();
      final side = FaceDigitLayout.side * background.zoom / 100;
      canvas
        ..drawImageRect(
          image,
          Rect.fromCenter(
            center: Offset(image.width / 2, image.height / 2),
            width: crop,
            height: crop,
          ),
          Rect.fromCenter(
            center: _centre + Offset(background.x, background.y) * _unit,
            width: side,
            height: side,
          ),
          Paint()..filterQuality = FilterQuality.high,
        )
        ..drawRect(
          whole,
          Paint()..color = Colors.black.withValues(alpha: background.dim / 100),
        );
      return;
    }
    final paint = Paint()..color = colourOf(value: background.colour);
    if (background.fill == FaceFill.gradient) {
      final colors = [paint.color, colourOf(value: background.endColour)];
      final stops = [background.start / 100, 1.0];
      final turn = background.angle * pi / 180;
      final half = Offset(-sin(turn), cos(turn)) * 233;
      paint.shader = background.shape == FaceGradientShape.radial
          ? ui.Gradient.radial(_centre, 233, colors, stops)
          : ui.Gradient.linear(_centre - half, _centre + half, colors, stops);
    }
    canvas.drawRect(whole, paint);
  }

  void _disc(Canvas canvas) {
    final disc = design.disc;
    if (disc.size <= 0) {
      return;
    }
    final at = _centre + Offset(0, disc.y * _unit);
    final radius = disc.size * _unit;
    canvas.drawCircle(
      at,
      radius,
      Paint()..color = colourOf(value: disc.colour),
    );
    if (disc.line > 0) {
      canvas.drawCircle(
        at,
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = disc.line * _unit
          ..color = colourOf(value: disc.lineColour),
      );
    }
  }

  void _ring(
    Canvas canvas,
    FaceRing ring, {
    required FaceLiveData data,
    required bool bakedOnly,
  }) {
    if (ring.source == FaceRingSource.none) {
      return;
    }
    final box = Rect.fromCircle(center: _centre, radius: ring.radius * _unit);
    final begin = (ring.start - 90) * pi / 180;
    void arc(Color colour, double share) {
      final sweep = 2 * pi * share.clamp(0, 1);
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = ring.width * _unit
        ..strokeCap = ring.look == FaceRingLook.round
            ? StrokeCap.round
            : StrokeCap.butt
        ..color = colour;
      if (sweep <= 0) {
        return;
      }
      if (ring.look != FaceRingLook.dashed) {
        canvas.drawArc(box, begin, sweep, false, paint);
        return;
      }
      // One 3-unit dash every 8 units of the filled length, like the mockup.
      for (var i = 0; i < (sweep * ring.radius / 8).round(); i++) {
        canvas.drawArc(
          box,
          begin + i * 8 / ring.radius,
          3 / ring.radius,
          false,
          paint,
        );
      }
    }

    if (ring.track) {
      arc(colourOf(value: ring.trackColour).withValues(alpha: 0.2), 1);
    }
    if (!bakedOnly) {
      arc(colourOf(value: ring.colour), _share(ring.source, data));
    }
  }

  double _share(FaceRingSource source, FaceLiveData data) => switch (source) {
    FaceRingSource.steps => data.steps / max(1, data.stepGoal),
    FaceRingSource.calories => data.calories / max(1, data.calorieGoal),
    FaceRingSource.battery => data.battery / 100,
    FaceRingSource.seconds => data.now.second / 60,
    FaceRingSource.plain || FaceRingSource.none => 1,
  };

  void _marks(Canvas canvas, FaceMarks marks) {
    if (marks.style == FaceMarkStyle.none) {
      return;
    }
    final paint = Paint()
      ..color = colourOf(
        value: marks.colour,
      ).withValues(alpha: marks.opacity / 100)
      ..strokeCap = marks.round ? StrokeCap.round : StrokeCap.butt;
    for (var layer = 0; layer < marks.rings; layer++) {
      for (var i = 0; i < marks.count; i++) {
        final turn = 2 * pi * i / marks.count;
        final quarter = (i * 4) % marks.count == 0;
        final width = marks.width * (marks.bold && quarter ? 1.9 : 1) * _unit;
        final radius = 98 - marks.inset - layer * marks.gap;
        final along = Offset(sin(turn), -cos(turn)) * _unit;
        if (marks.style == FaceMarkStyle.dots) {
          canvas.drawCircle(_centre + along * radius, width / 2, paint);
        } else {
          canvas.drawLine(
            _centre + along * radius,
            _centre + along * (radius - marks.length),
            paint..strokeWidth = width,
          );
        }
      }
    }
  }

  void _numbers(Canvas canvas) {
    final numbers = design.numbers;
    if (numbers.show == FaceNumberSet.none) {
      return;
    }
    const roman = [
      'XII',
      'I',
      'II',
      'III',
      'IV',
      'V',
      'VI',
      'VII',
      'VIII',
      'IX',
      'X',
      'XI',
    ];
    final step = numbers.show == FaceNumberSet.quarters ? 3 : 1;
    for (var i = 0; i < 12; i += step) {
      final turn = 2 * pi * i / 12;
      final at =
          _centre +
          Offset(sin(turn), -cos(turn)) * (98 - numbers.inset) * _unit;
      final label = switch (numbers.script) {
        FaceNumberScript.roman => roman[i],
        FaceNumberScript.twentyFour => '${i == 0 ? 24 : i + 12}',
        FaceNumberScript.twelve => '${i == 0 ? 12 : i}',
      };
      canvas
        ..save()
        ..translate(at.dx, at.dy)
        ..rotate(numbers.turn ? turn : 0);
      _text(
        canvas,
        text: label,
        at: Offset.zero,
        size: numbers.size * _unit,
        colour: colourOf(value: numbers.colour),
        font: numbers.font,
        weight: numbers.weight,
      );
      canvas.restore();
    }
  }

  static String _pad(int value) => value.toString().padLeft(2, '0');

  String _info(FaceText slot, FaceLiveData data) {
    final now = data.now;
    final (value, unit) = switch (slot.source) {
      FaceInfoSource.none => ('', ''),
      FaceInfoSource.text => (slot.text, ''),
      FaceInfoSource.date => ('${_days[now.weekday - 1]} ${_pad(now.day)}', ''),
      FaceInfoSource.month => (
        '${_pad(now.day)} ${_months[now.month - 1]}',
        '',
      ),
      FaceInfoSource.steps => (
        data.steps.toString().replaceAllMapped(
          RegExp(r'\B(?=(\d{3})+$)'),
          (_) => ',',
        ),
        ' STEPS',
      ),
      FaceInfoSource.heart => (
        data.heartRate > 0 ? '${data.heartRate}' : '--',
        ' BPM',
      ),
      FaceInfoSource.calories => ('${data.calories}', ' KCAL'),
      FaceInfoSource.distance => (data.distanceKm.toStringAsFixed(1), ' KM'),
      FaceInfoSource.sleep => (
        '${data.sleepMinutes ~/ 60}:${_pad(data.sleepMinutes % 60)}',
        ' SLEEP',
      ),
      FaceInfoSource.battery => ('${data.battery}', '%'),
      FaceInfoSource.weather => (
        data.temperatureC == null ? '--' : '${data.temperatureC}°C',
        data.weather.isEmpty ? '' : ' ${data.weather}',
      ),
    };
    return slot.unit ? '$value$unit' : value;
  }

  void _slot(Canvas canvas, FaceText slot, {required FaceLiveData data}) {
    final content = _info(slot, data);
    if (content.isEmpty) {
      return;
    }
    final at = _centre + Offset(slot.x, slot.y) * _unit;
    final size = slot.size * _unit;
    final painter = TextPainter(
      text: TextSpan(
        text: content,
        style: FaceDigitLayout.textStyle(
          font: slot.font,
          weight: slot.weight,
          size: size,
          colour: colourOf(value: slot.colour),
          spacing: slot.spacing * _unit,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    _box(
      canvas,
      box: slot.box,
      at: at,
      width: painter.width,
      height: size * 1.1,
      pad: slot.pad * _unit,
      fill: slot.boxColour,
      line: slot.line * _unit,
      lineColour: slot.lineColour,
    );
    painter
      ..paint(canvas, at - Offset(painter.width, painter.height) / 2)
      ..dispose();
  }

  void _path(Canvas canvas, FaceHand hand) {
    canvas.drawCircle(
      _centre,
      hand.length * _unit,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2 * _unit
        ..color = colourOf(value: 'auto').withValues(alpha: 0.14),
    );
  }

  void _hand(
    Canvas canvas,
    FaceHand hand, {
    required double degrees,
    required String label,
  }) {
    if (hand.shape == FaceHandShape.none) {
      return;
    }
    final colour = colourOf(value: hand.colour);
    final width = hand.width;
    final tip = -hand.length;
    final end = hand.tail;
    final wide = tip * 0.7;
    final fill = Paint()..color = colour;
    final outline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeJoin = StrokeJoin.round
      ..color = colour;
    final look = hand.hollow ? outline : fill;
    Path polygon(List<Offset> points) => Path()..addPolygon(points, true);
    canvas
      ..save()
      ..translate(_centre.dx, _centre.dy)
      ..scale(_unit)
      ..rotate(degrees * pi / 180);
    void disc() => canvas.drawCircle(Offset(0, tip), width / 2, look);
    switch (hand.shape) {
      case FaceHandShape.baton:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTRB(-width / 2, tip, width / 2, end),
            Radius.circular(min(width / 2, hand.round)),
          ),
          look,
        );
      case FaceHandShape.needle:
        canvas.drawPath(
          polygon([
            Offset(0, tip),
            Offset(width / 2, end),
            Offset(-width / 2, end),
          ]),
          look,
        );
      case FaceHandShape.sword:
        canvas.drawPath(
          polygon([
            Offset(0, tip),
            Offset(width / 2, wide),
            Offset(width / 4, end),
            Offset(-width / 4, end),
            Offset(-width / 2, wide),
          ]),
          look,
        );
      case FaceHandShape.lollipop:
        canvas.drawLine(
          Offset(0, end),
          Offset(0, tip + width / 2),
          Paint()
            ..color = colour
            ..strokeWidth = max(1, width / 4)
            ..strokeCap = StrokeCap.round,
        );
        disc();
      case FaceHandShape.dot:
        disc();
      case FaceHandShape.number:
        disc();
        // The number stays upright however the hand turns.
        canvas
          ..translate(0, tip)
          ..rotate(-degrees * pi / 180);
        final light = 0.2126 * colour.r + 0.7152 * colour.g + 0.0722 * colour.b;
        _text(
          canvas,
          text: label,
          at: Offset.zero,
          size: width * 0.37,
          colour: hand.hollow
              ? colour
              : light * 255 > 150
              ? _ink
              : Colors.white,
          font: FaceFont.mono,
          weight: FaceWeight.bold,
        );
      case FaceHandShape.none:
        break;
    }
    canvas.restore();
  }

  void _time(Canvas canvas, {required FaceLiveData data}) {
    final time = design.time;
    if (time.layout == FaceTimeLayout.hidden) {
      return;
    }
    final layout = FaceDigitLayout.of(design: design);
    final colour = colourOf(value: time.colour);
    if (time.layout == FaceTimeLayout.digits) {
      _box(
        canvas,
        box: time.box,
        at: layout.bounds.center,
        width: layout.bounds.width,
        height: layout.fontSize * 1.1,
        pad: time.pad * _unit,
        fill: time.boxColour,
        line: time.line * _unit,
        lineColour: time.lineColour,
      );
    }
    void glyph(String text, Offset at) => _text(
      canvas,
      text: text,
      at: at,
      size: layout.fontSize,
      colour: colour,
      font: time.font,
      weight: time.weight,
    );
    final colon = layout.colon;
    if (colon != null) {
      glyph(':', colon);
    }
    if (!digits) {
      return;
    }
    final shown = layout.positions.length == 4
        ? '${_pad(data.now.hour)}${_pad(data.now.minute)}'
        : '';
    for (var i = 0; i < layout.positions.length; i++) {
      glyph(
        shown[i],
        Offset(
          layout.positions[i].x + layout.digitWidth / 2,
          layout.positions[i].y + layout.digitHeight / 2,
        ),
      );
    }
  }

  void _box(
    Canvas canvas, {
    required FaceBox box,
    required Offset at,
    required double width,
    required double height,
    required double pad,
    required String fill,
    required double line,
    required String lineColour,
  }) {
    if (box == FaceBox.none) {
      return;
    }
    final shape = box == FaceBox.round
        ? RRect.fromRectAndRadius(
            Rect.fromCircle(center: at, radius: width / 2 + pad),
            Radius.circular(width / 2 + pad),
          )
        : RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: at,
              width: width + pad * 2,
              height: height + pad * 2,
            ),
            Radius.circular(height / 2 + pad),
          );
    canvas.drawRRect(shape, Paint()..color = colourOf(value: fill));
    if (line > 0) {
      canvas.drawRRect(
        shape,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = line
          ..color = colourOf(value: lineColour),
      );
    }
  }

  void _text(
    Canvas canvas, {
    required String text,
    required Offset at,
    required double size,
    required Color colour,
    required FaceFont font,
    required FaceWeight weight,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: FaceDigitLayout.textStyle(
          font: font,
          weight: weight,
          size: size,
          colour: colour,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter
      ..paint(canvas, at - Offset(painter.width, painter.height) / 2)
      ..dispose();
  }

  @override
  bool shouldRepaint(FaceDesignPainter oldDelegate) =>
      oldDelegate.design != design ||
      oldDelegate.accent != accent ||
      oldDelegate.photo != photo ||
      oldDelegate.digits != digits ||
      oldDelegate.live != live;
}
