import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../domain/entities/custom_face_pixels.dart';
import '../../domain/entities/face_design.dart';
import '../../domain/enums/face_time_layout.dart';
import 'face_design_painter.dart';
import 'face_digit_layout.dart';
import 'face_live_elements.dart';
import 'face_live_sprites.dart';
import 'starter_face_renderer.dart';

abstract final class FaceDesignRenderer {
  static const int _thumbnailSide = 280;

  static Future<CustomFacePixels> render({
    required FaceDesign design,
    required Color accent,
  }) => _render(
    design: FaceLiveElements.fitted(design: design),
    accent: accent,
  );

  static Future<CustomFacePixels> _render({
    required FaceDesign design,
    required Color accent,
  }) async {
    final photo = await decodePhoto(design: design);
    final layout = FaceDigitLayout.of(design: design);
    final time = design.time;

    final live = await FaceLiveElements.of(design: design, accent: accent);
    final background = FaceLiveElements.backgroundOf(design: design);

    Future<Uint8List> face({required int side, required bool digits}) =>
        StarterFaceRenderer.pixels(
          width: side,
          height: side,
          draw: (canvas) {
            canvas.drawColor(Colors.black, BlendMode.src);
            FaceDesignPainter(
              design: digits ? design : background,
              accent: accent,
              photo: photo,
              digits: digits,
            ).paint(canvas, Size.square(side.toDouble()));
            if (!digits) {
              for (final label in live.labels) {
                TextPainter(
                    text: TextSpan(text: label.text, style: label.style),
                    textDirection: TextDirection.ltr,
                  )
                  ..layout()
                  ..paint(canvas, label.at)
                  ..dispose();
              }
            }
          },
        );

    final colour = FaceDesignPainter(
      design: design,
      accent: accent,
    ).colourOf(value: time.colour);

    final style = FaceDigitLayout.textStyle(
      font: time.font,
      weight: time.weight,
      size: layout.fontSize,
      colour: colour,
    );
    Future<Uint8List> digit(int value) async =>
        time.layout == FaceTimeLayout.hidden
        ? Uint8List(layout.digitWidth * layout.digitHeight * 4)
        : (await FaceLiveSprites.glyph(
            text: '$value',
            width: layout.digitWidth,
            height: layout.digitHeight,
            style: style,
          )).rgba;

    final pixels = CustomFacePixels(
      background: await face(side: FaceDigitLayout.side, digits: false),
      digits: [for (var value = 0; value < 10; value++) await digit(value)],
      digitWidth: layout.digitWidth,
      digitHeight: layout.digitHeight,
      positions: layout.positions,
      thumbnail: await face(side: _thumbnailSide, digits: true),
      elements: live.elements,
    );
    photo?.dispose();
    return pixels;
  }

  static Future<ui.Image?> decodePhoto({required FaceDesign design}) async {
    final bytes = design.background.photo;
    if (bytes == null) {
      return null;
    }
    final codec = await ui.instantiateImageCodec(bytes);
    try {
      return (await codec.getNextFrame()).image;
    } finally {
      codec.dispose();
    }
  }
}
