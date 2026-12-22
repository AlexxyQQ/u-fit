import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../config/constants/gen/locale_keys.g.dart';
import '../design/app_motion.dart';
import '../design/app_radius.dart';

class ProgressDots extends StatelessWidget {
  const ProgressDots({required this.count, required this.current, super.key});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final duration = AppMotion.reduced(context)
        ? Duration.zero
        : AppMotion.notch;
    return Semantics(
      label: LocaleKeys.common_stepOf.tr(
        namedArgs: {'current': '${current + 1}', 'total': '$count'},
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < count; i++)
            AnimatedContainer(
              duration: duration,
              curve: AppMotion.detent,
              width: i == current ? 16 : 5,
              height: 5,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              decoration: BoxDecoration(
                color: i == current
                    ? scheme.primary
                    : i < current
                    ? scheme.tertiary.withValues(alpha: 0.85)
                    : scheme.onSurfaceVariant.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
            ),
        ],
      ),
    );
  }
}
