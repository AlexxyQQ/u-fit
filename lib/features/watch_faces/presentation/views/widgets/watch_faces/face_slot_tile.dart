import 'package:flutter/material.dart';

import '../../../../../../core/presentation/presentation_exports.dart';

/// Mockup `.slot-grid .dial-thumb-btn`: a 56 dial over a bold 11px label.
class FaceSlotTile extends StatelessWidget {
  const FaceSlotTile({
    required this.identifier,
    required this.label,
    required this.icon,
    required this.artworkLabel,
    required this.selected,
    required this.onTap,
    this.artwork,
    this.preview,
    super.key,
  });

  static const double dialSize = 56;

  final String identifier;
  final String label;
  final IconData icon;
  final String? artwork;
  final Widget? preview;
  final String artworkLabel;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final radius = BorderRadius.circular(AppRadius.md);
    final dial = Container(
      width: dialSize,
      height: dialSize,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: scheme.onSurface),
    );
    return MergeSemantics(
      child: Semantics(
        identifier: identifier,
        button: true,
        selected: selected,
        child: Material(
          color: selected
              ? Color.alphaBlend(
                  scheme.primary.withValues(alpha: 0.14),
                  scheme.surfaceContainer,
                )
              : scheme.surfaceContainer,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(
              color: selected ? scheme.primary : scheme.outlineVariant,
              width: 1.5,
            ),
          ),
          child: InkWell(
            key: Key(identifier),
            borderRadius: radius,
            onTap: () {
              FeedbackScope.cue(context, cue: FeedbackCue.detent);
              onTap();
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 3.5,
                vertical: 9.5,
              ),
              child: Column(
                children: [
                  Notch(
                    active: selected,
                    child: preview != null
                        ? Semantics(
                            image: true,
                            label: artworkLabel,
                            child: ExcludeSemantics(
                              child: ClipOval(
                                child: SizedBox.square(
                                  dimension: dialSize,
                                  child: preview,
                                ),
                              ),
                            ),
                          )
                        : artwork == null
                        ? ExcludeSemantics(child: dial)
                        : ClipOval(
                            child: Image.asset(
                              artwork!,
                              width: dialSize,
                              height: dialSize,
                              fit: BoxFit.cover,
                              semanticLabel: artworkLabel,
                              frameBuilder: (context, child, frame, sync) =>
                                  frame == null && !sync ? dial : child,
                              errorBuilder: (context, error, stack) =>
                                  ExcludeSemantics(child: dial),
                            ),
                          ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      fontVariations: const [FontVariation('wght', 700)],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
