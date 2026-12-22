import 'package:flutter/material.dart';

import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../enums/report_sort.dart';

class ReportSortChips extends StatelessWidget {
  const ReportSortChips({
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final ReportSort selected;
  final ValueChanged<ReportSort> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final radius = BorderRadius.circular(12);
    return Row(
      spacing: 6,
      children: [
        for (final sort in ReportSort.values)
          Expanded(
            child: Semantics(
              identifier: sort.identifier,
              button: true,
              selected: sort == selected,
              inMutuallyExclusiveGroup: true,
              child: Tactile(
                child: Notch(
                  active: sort == selected,
                  child: Material(
                    key: Key(sort.identifier),
                    color: sort == selected
                        ? scheme.onSurface
                        : scheme.surfaceContainerHighest,
                    shape: RoundedRectangleBorder(
                      borderRadius: radius,
                      side: BorderSide(
                        color: sort == selected
                            ? scheme.onSurface
                            : scheme.outlineVariant,
                      ),
                    ),
                    child: InkWell(
                      borderRadius: radius,
                      onTap: () {
                        FeedbackScope.cue(context, cue: FeedbackCue.detent);
                        onSelected(sort);
                      },
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 44),
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.xs,
                            ),
                            child: Text(
                              sort.title,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.labelMedium?.copyWith(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: sort == selected
                                    ? scheme.surface
                                    : scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
