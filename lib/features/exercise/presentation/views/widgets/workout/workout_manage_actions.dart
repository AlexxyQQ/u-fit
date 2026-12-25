import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';

class WorkoutManageActions extends StatelessWidget {
  const WorkoutManageActions({
    required this.enabled,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  final bool enabled;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      spacing: 10,
      children: [
        Expanded(
          child: Semantics(
            identifier: 'workout_edit_button',
            child: OutlinedButton.icon(
              key: const Key('workout_edit_button'),
              style: OutlinedButton.styleFrom(minimumSize: const Size(0, 46)),
              onPressed: enabled ? onEdit : null,
              icon: const Icon(Icons.edit_outlined),
              label: Text(LocaleKeys.common_words_edit.tr()),
            ),
          ),
        ),
        Expanded(
          child: Semantics(
            identifier: 'workout_delete_button',
            child: OutlinedButton.icon(
              key: const Key('workout_delete_button'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 46),
                foregroundColor: scheme.error,
                side: BorderSide(color: scheme.error.withValues(alpha: 0.5)),
              ),
              onPressed: enabled ? onDelete : null,
              icon: const Icon(Icons.delete_outline_rounded),
              label: Text(LocaleKeys.common_words_delete.tr()),
            ),
          ),
        ),
      ],
    );
  }
}
