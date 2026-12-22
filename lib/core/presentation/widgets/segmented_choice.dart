import 'package:flutter/material.dart';

import '../../services/feedback/domain/enums/feedback_cue.dart';
import '../design/app_motion.dart';
import '../design/app_radius.dart';
import '../design/app_spacing.dart';
import '../feedback/feedback_scope.dart';

class SegmentedChoice<T> extends StatelessWidget {
  const SegmentedChoice({
    required this.identifier,
    required this.options,
    required this.selected,
    required this.labelOf,
    required this.onSelected,
    super.key,
  });

  final String identifier;
  final List<T> options;
  final T? selected;
  final String Function(T option) labelOf;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final index = options.indexWhere((option) => option == selected);
    final radius = BorderRadius.circular(AppRadius.sm);
    return Material(
      type: MaterialType.transparency,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
        child: Stack(
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: AppSpacing.xs,
              bottom: AppSpacing.xs,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest,
                  borderRadius: radius,
                  border: Border.all(color: scheme.outlineVariant),
                ),
              ),
            ),
            if (index >= 0)
              Positioned.fill(
                top: 7,
                bottom: 7,
                child: AnimatedAlign(
                  duration: AppMotion.reduced(context)
                      ? Duration.zero
                      : AppMotion.notch,
                  curve: AppMotion.detent,
                  alignment: Alignment(
                    options.length == 1
                        ? 0
                        : -1 + 2 * index / (options.length - 1),
                    0,
                  ),
                  child: FractionallySizedBox(
                    widthFactor: 1 / options.length,
                    heightFactor: 1,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: scheme.onSurface,
                        borderRadius: radius,
                      ),
                    ),
                  ),
                ),
              ),
            Row(
              children: [
                for (final (position, option) in options.indexed)
                  Expanded(
                    child: MergeSemantics(
                      child: Semantics(
                        identifier: '${identifier}_$position',
                        button: true,
                        selected: position == index,
                        inMutuallyExclusiveGroup: true,
                        child: InkWell(
                          key: Key('${identifier}_$position'),
                          borderRadius: radius,
                          onTap: () {
                            FeedbackScope.cue(context, cue: FeedbackCue.detent);
                            onSelected(option);
                          },
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 48),
                            child: Center(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.xs,
                                  vertical: AppSpacing.sm,
                                ),
                                child: Text(
                                  labelOf(option),
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: position == index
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
              ],
            ),
          ],
        ),
      ),
    );
  }
}
