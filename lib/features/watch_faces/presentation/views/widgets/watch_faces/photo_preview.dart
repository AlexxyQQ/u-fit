import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../core/presentation/presentation_exports.dart';

/// Mockup `.photo-preview`: a 112 round sample picture with the time and the
/// two chosen lines laid over it as the watch will draw them.
class PhotoPreview extends StatelessWidget {
  const PhotoPreview({
    required this.timeAtBottom,
    required this.above,
    required this.below,
    required this.colour,
    super.key,
  });

  final bool timeAtBottom;
  final String above;
  final String below;
  final Color colour;

  static const double size = 112;
  static const double _rim = 4;
  static const double _view = 200;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    // The mockup draws on a 200 unit canvas; this is that canvas at 104.
    const scale = (size - _rim * 2) / _view;
    final y = timeAtBottom ? 140.0 : 66.0;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFF35507A),
        border: Border.all(
          color: dark ? WatchColors.rim : const Color(0xFFA7AAB4),
          width: _rim,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          for (final (dy, fontSize, text) in [
            (-30.0, 15.0, above),
            (8.0, 42.0, DateFormat.Hm().format(DateTime.now())),
            (30.0, 15.0, below),
          ])
            Positioned(
              left: 0,
              right: 0,
              top: (y + dy - fontSize) * scale,
              child: Text(
                text,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.clip,
                style: TextStyle(
                  fontSize: fontSize * scale,
                  height: 1,
                  fontWeight: FontWeight.w700,
                  color: colour,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
