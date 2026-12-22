import 'dart:async';
import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../../domain/entities/prepared_photo.dart';

/// Mockup `.photo-preview`: a 112 round sample picture with the time and the
/// two chosen lines laid over it as the watch will draw them.
class PhotoPreview extends StatefulWidget {
  const PhotoPreview({
    required this.timeAtBottom,
    required this.above,
    required this.below,
    required this.colour,
    this.diameter = size,
    this.rim = _rim,
    this.photo,
    this.photoWidth = 0,
    this.photoHeight = 0,
    super.key,
  });

  final bool timeAtBottom;
  final String above;
  final String below;
  final Color colour;
  final double diameter;
  final double rim;
  final PreparedPhoto? photo;
  final int photoWidth;
  final int photoHeight;

  static const double size = 112;
  static const double _rim = 4;
  static const double _view = 200;

  @override
  State<PhotoPreview> createState() => _PhotoPreviewState();
}

class _PhotoPreviewState extends State<PhotoPreview> {
  ui.Image? _image;

  @override
  void initState() {
    super.initState();
    unawaited(_decode());
  }

  @override
  void didUpdateWidget(PhotoPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.photo, widget.photo) ||
        oldWidget.photoWidth != widget.photoWidth ||
        oldWidget.photoHeight != widget.photoHeight) {
      unawaited(_decode());
    }
  }

  @override
  void dispose() {
    _image?.dispose();
    super.dispose();
  }

  Future<void> _decode() async {
    final photo = widget.photo;
    final width = widget.photoWidth;
    final height = widget.photoHeight;
    if (photo == null ||
        width <= 0 ||
        height <= 0 ||
        photo.thumbRgba.length != width * height * 4) {
      if (_image != null) {
        final old = _image;
        setState(() => _image = null);
        old?.dispose();
      }
      return;
    }
    final completer = Completer<ui.Image>();
    ui.decodeImageFromPixels(
      photo.thumbRgba,
      width,
      height,
      ui.PixelFormat.rgba8888,
      completer.complete,
    );
    final decoded = await completer.future;
    if (!mounted || !identical(widget.photo, photo)) {
      decoded.dispose();
      return;
    }
    final old = _image;
    setState(() => _image = decoded);
    old?.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    // The mockup draws on a 200 unit canvas; this is that canvas at 104.
    final scale = (widget.diameter - widget.rim * 2) / PhotoPreview._view;
    final y = widget.timeAtBottom ? 140.0 : 66.0;
    final image = _image;
    return Container(
      width: widget.diameter,
      height: widget.diameter,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFF35507A),
        border: widget.rim > 0
            ? Border.all(
                color: dark ? WatchColors.rim : const Color(0xFFA7AAB4),
                width: widget.rim,
              )
            : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          if (image != null)
            Positioned.fill(
              child: RawImage(image: image, fit: BoxFit.cover),
            ),
          for (final (dy, fontSize, text) in [
            (-30.0, 15.0, widget.above),
            (8.0, 42.0, DateFormat.Hm().format(DateTime.now())),
            (30.0, 15.0, widget.below),
          ])
            Positioned(
              left: 0,
              right: 0,
              top: (y + dy - fontSize) * scale,
              child: Text(
                text,
                textAlign: TextAlign.center,
                textScaler: TextScaler.noScaling,
                maxLines: 1,
                overflow: TextOverflow.clip,
                style: TextStyle(
                  fontSize: fontSize * scale,
                  height: 1,
                  fontWeight: FontWeight.w700,
                  color: widget.colour,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
