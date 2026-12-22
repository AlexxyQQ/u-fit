import 'package:flutter/material.dart';

import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../enums/face_part.dart';

/// Mockup `.face-chip-btn`.
class FacePartChip extends StatelessWidget {
  const FacePartChip({
    required this.part,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final FacePart part;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fill = selected ? scheme.primaryContainer : null;
    return Semantics(
      identifier: 'face_part_${part.name}',
      button: true,
      selected: selected,
      child: Tactile(
        child: Material(
          color: fill ?? scheme.onSurface.withValues(alpha: 0.06),
          shape: StadiumBorder(
            side: BorderSide(color: fill ?? scheme.outlineVariant),
          ),
          child: InkWell(
            key: Key('face_part_${part.name}'),
            customBorder: const StadiumBorder(),
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Center(
                  widthFactor: 1,
                  child: Text(
                    part.label,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: selected
                          ? scheme.onPrimaryContainer
                          : scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
