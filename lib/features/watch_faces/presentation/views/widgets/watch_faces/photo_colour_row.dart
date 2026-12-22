import 'package:flutter/material.dart';

import '../../../../../../core/presentation/widgets/seed_swatch.dart';
import '../../../enums/photo_text_colour.dart';

/// Mockup `.dot-row`: six 28 swatches spread across the card, 44 high to tap.
class PhotoColourRow extends StatelessWidget {
  const PhotoColourRow({
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final int? selected;

  /// Null while the style cannot be changed.
  final ValueChanged<PhotoTextColour>? onSelected;

  @override
  Widget build(BuildContext context) {
    final change = onSelected;
    return Opacity(
      opacity: change == null ? 0.45 : 1,
      child: IgnorePointer(
        ignoring: change == null,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (final colour in PhotoTextColour.values)
              SeedSwatch(
                identifier: 'watch_faces_photo_color_${colour.rgb565}',
                label: colour.label,
                selected: colour.rgb565 == selected,
                color: colour.color,
                diameter: 28,
                hit: const Size(38, 44),
                onTap: () => change?.call(colour),
              ),
          ],
        ),
      ),
    );
  }
}
