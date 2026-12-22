import 'package:flutter/material.dart';

import '../../../../../../core/presentation/presentation_exports.dart';

class WorkoutHeroFoot extends StatelessWidget {
  const WorkoutHeroFoot({required this.distance, super.key});

  final String distance;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final space = distance.indexOf(' ');
    final number = space < 0 ? distance : distance.substring(0, space);
    final unit = space < 0 ? '' : distance.substring(space + 1);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Wrap(
        spacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          GlyphIcon(
            glyph: Glyphs.route,
            size: 20,
            color: scheme.onSurfaceVariant,
          ),
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: Text(
              number,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontSize: 34,
                letterSpacing: 0,
                height: 1,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          Text(
            unit,
            style: theme.textTheme.labelMedium?.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
