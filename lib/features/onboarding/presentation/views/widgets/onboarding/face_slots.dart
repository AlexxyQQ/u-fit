import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';

class FaceSlots extends StatelessWidget {
  const FaceSlots({super.key});

  static const int _target = 7;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Semantics(
      container: true,
      image: true,
      label: LocaleKeys.features_onboarding_face_slots.tr(
        namedArgs: {'slot': '$_target'},
      ),
      excludeSemantics: true,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          spacing: 5,
          children: [
            for (var slot = 1; slot <= _target; slot++)
              Container(
                width: slot == _target ? 30 : 22,
                height: slot == _target ? 30 : 22,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: slot == _target ? scheme.primaryContainer : null,
                  border: Border.all(
                    color: slot == _target
                        ? scheme.primaryContainer
                        : scheme.outlineVariant,
                    width: 1.5,
                  ),
                ),
                child: Text(
                  '$slot',
                  textScaler: TextScaler.noScaling,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: slot == _target
                        ? scheme.onPrimaryContainer
                        : scheme.onSurfaceVariant,
                  ),
                ),
              ),
            Text(
              LocaleKeys.features_onboarding_face_goesTo.tr(
                namedArgs: {'slot': '$_target'},
              ),
              style: theme.textTheme.labelMedium,
            ),
          ],
        ),
      ),
    );
  }
}
