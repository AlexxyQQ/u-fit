import 'package:flutter/material.dart';

import '../../../../../../core/presentation/presentation_exports.dart';

/// Mockup `.app-sheet` with `.sheet-option` rows; pops the chosen value.
Future<T?> showSettingsPicker<T>({
  required BuildContext context,
  required String title,
  required List<({T value, String label})> options,
  required T selected,
}) => ModalService.showSheet<T>(
  context: context,
  builder: (context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return AppBottomSheet(
      title: title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, option) in options.indexed)
            Semantics(
              identifier: 'settings_picker_option_$i',
              button: true,
              selected: option.value == selected,
              child: Material(
                color: option.value == selected
                    ? scheme.primary.withValues(alpha: 0.18)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(AppRadius.sm),
                child: InkWell(
                  key: Key('settings_picker_option_$i'),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  onTap: () => Navigator.of(context).pop(option.value),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              option.label,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                fontSize: 14,
                                fontWeight: option.value == selected
                                    ? FontWeight.w700
                                    : null,
                              ),
                            ),
                          ),
                          if (option.value == selected)
                            Icon(
                              Icons.check_rounded,
                              size: 18,
                              color: scheme.primary,
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  },
);
