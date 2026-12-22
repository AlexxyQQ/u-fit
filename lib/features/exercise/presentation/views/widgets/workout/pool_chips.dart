import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../../domain/enums/pool_length.dart';

class PoolChips extends StatelessWidget {
  const PoolChips({
    required this.selected,
    required this.onSelected,
    super.key,
  });

  static const double width = 150;

  final PoolLength selected;
  final ValueChanged<PoolLength> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final radius = BorderRadius.circular(12);
    return SizedBox(
      width: width,
      child: Row(
        spacing: 6,
        children: [
          for (final pool in PoolLength.values)
            Expanded(
              child: Semantics(
                identifier: 'live_workout_pool_${pool.meters}',
                button: true,
                selected: pool == selected,
                inMutuallyExclusiveGroup: true,
                child: Tactile(
                  child: Notch(
                    active: pool == selected,
                    child: Material(
                      key: Key('live_workout_pool_${pool.meters}'),
                      color: pool == selected
                          ? scheme.onSurface
                          : scheme.surfaceContainerHighest,
                      shape: RoundedRectangleBorder(
                        borderRadius: radius,
                        side: BorderSide(
                          color: pool == selected
                              ? scheme.onSurface
                              : scheme.outlineVariant,
                        ),
                      ),
                      child: InkWell(
                        borderRadius: radius,
                        onTap: () {
                          FeedbackScope.cue(context, cue: FeedbackCue.detent);
                          onSelected(pool);
                        },
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 44),
                          child: Center(
                            child: Text(
                              LocaleKeys.features_exercise_units_pool.tr(
                                namedArgs: {'value': '${pool.meters}'},
                              ),
                              textAlign: TextAlign.center,
                              style: theme.textTheme.labelMedium?.copyWith(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: pool == selected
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
        ],
      ),
    );
  }
}
