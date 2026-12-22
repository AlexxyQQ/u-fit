import 'package:flutter/material.dart';

import '../design/app_radius.dart';
import 'scale_band.dart';
import 'scale_mark.dart';

class BandScale extends StatelessWidget {
  const BandScale({
    required this.min,
    required this.max,
    required this.bands,
    required this.marks,
    required this.semanticLabel,
    super.key,
  });

  final double min;
  final double max;
  final List<ScaleBand> bands;
  final List<ScaleMark> marks;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final captionHeight = marks.any((mark) => mark.caption.isNotEmpty)
        ? MediaQuery.textScalerOf(context).scale(13) * 1.4
        : 0.0;
    return Semantics(
      label: semanticLabel,
      image: true,
      excludeSemantics: true,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Padding(
            padding: EdgeInsets.only(top: captionHeight + 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 3,
              children: [
                for (final (index, band) in bands.indexed)
                  Expanded(
                    flex:
                        ((band.upTo -
                                    (index == 0
                                        ? min
                                        : bands[index - 1].upTo)) *
                                100)
                            .round(),
                    child: Column(
                      spacing: 8,
                      children: [
                        Container(
                          height: 8,
                          decoration: BoxDecoration(
                            color: band.color,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                        ),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            band.label,
                            maxLines: 1,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          Positioned.fill(
            child: LayoutBuilder(
              builder: (context, constraints) => Stack(
                clipBehavior: Clip.none,
                children: [
                  for (final (index, mark) in marks.indexed) ...[
                    Positioned(
                      left:
                          constraints.maxWidth *
                              ((mark.value - min) / (max - min)).clamp(0, 1) -
                          2,
                      top: captionHeight,
                      child: Container(
                        key: Key('band_scale_mark_$index'),
                        width: 4,
                        height: 16,
                        decoration: BoxDecoration(
                          color: scheme.onSurface,
                          borderRadius: BorderRadius.circular(2),
                          boxShadow: [
                            BoxShadow(color: scheme.surface, spreadRadius: 2),
                          ],
                        ),
                      ),
                    ),
                    if (mark.caption.isNotEmpty)
                      Positioned(
                        left:
                            constraints.maxWidth *
                            ((mark.value - min) / (max - min)).clamp(0, 1),
                        top: 0,
                        child: FractionalTranslation(
                          translation: Offset(switch ((mark.value - min) /
                              (max - min)) {
                            < 0.12 => 0,
                            > 0.88 => -1,
                            _ => -0.5,
                          }, 0),
                          child: Text(
                            mark.caption,
                            style: theme.textTheme.titleSmall?.copyWith(
                              height: 1.4,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
