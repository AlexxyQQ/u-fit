import 'package:flutter/material.dart';

import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../../domain/enums/sport_kind.dart';
import 'sport_button.dart';

class SportGrid extends StatelessWidget {
  const SportGrid({
    required this.selected,
    required this.onSelected,
    this.enabled = true,
    super.key,
  });

  final SportKind selected;
  final ValueChanged<SportKind> onSelected;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    const sports = SportKind.values;
    return Column(
      spacing: AppSpacing.sm,
      children: [
        for (var i = 0; i < sports.length; i += 2)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.sm,
              children: [
                for (var j = i; j < i + 2 && j < sports.length; j++)
                  Expanded(
                    child: SportButton(
                      sport: sports[j],
                      selected: sports[j] == selected,
                      enabled: enabled,
                      onSelected: onSelected,
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
