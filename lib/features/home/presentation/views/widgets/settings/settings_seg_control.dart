import 'package:flutter/material.dart';

import '../../../../../../core/presentation/presentation_exports.dart';

/// Mockup `.seg-control`: a recessed track with a sliding active pill.
class SettingsSegControl<T> extends StatelessWidget {
  const SettingsSegControl({
    required this.identifier,
    required this.options,
    required this.selected,
    required this.onChanged,
    super.key,
  });

  final String identifier;
  final List<({T value, String label})> options;
  final T selected;
  final ValueChanged<T>? onChanged;

  static const double _pad = 3;
  static const double _gap = 3;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final count = options.length;
    final index = options.indexWhere((o) => o.value == selected);
    final change = onChanged;
    return Semantics(
      identifier: identifier,
      container: true,
      child: Opacity(
        opacity: change == null ? 0.45 : 1,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: scheme.onSurface.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Padding(
            padding: const EdgeInsets.all(_pad),
            child: LayoutBuilder(
              builder: (context, box) {
                final width = (box.maxWidth - _gap * (count - 1)) / count;
                return Stack(
                  children: [
                    if (index >= 0)
                      AnimatedPositioned(
                        duration: AppMotion.reduced(context)
                            ? Duration.zero
                            : AppMotion.base,
                        curve: AppMotion.detent,
                        left: index * (width + _gap),
                        top: 0,
                        bottom: 0,
                        width: width,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: scheme.onSurface,
                            borderRadius: BorderRadius.circular(9),
                          ),
                        ),
                      ),
                    Row(
                      spacing: _gap,
                      children: [
                        for (final (i, option) in options.indexed)
                          Expanded(
                            child: Semantics(
                              identifier: '${identifier}_$i',
                              button: true,
                              selected: i == index,
                              enabled: change != null,
                              child: InkWell(
                                key: Key('${identifier}_$i'),
                                borderRadius: BorderRadius.circular(9),
                                onTap: change == null
                                    ? null
                                    : () => change(option.value),
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    minHeight: 32,
                                  ),
                                  child: Center(
                                    child: AnimatedDefaultTextStyle(
                                      duration: AppMotion.fast,
                                      style: theme.textTheme.labelMedium!
                                          .copyWith(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: i == index
                                                ? scheme.surface
                                                : scheme.onSurfaceVariant,
                                          ),
                                      child: Text(
                                        option.label,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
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
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
