import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../core/presentation/presentation_exports.dart';

class ReportRecordActions extends StatelessWidget {
  const ReportRecordActions({
    required this.identifier,
    required this.metric,
    required this.onEdit,
    required this.onDeleteMetric,
    required this.onDeleteDay,
    super.key,
  });

  final String identifier;
  final String metric;
  final VoidCallback onEdit;
  final VoidCallback onDeleteMetric;
  final VoidCallback onDeleteDay;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final danger = TextButton.styleFrom(foregroundColor: scheme.error);
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.xs,
      children: [
        Semantics(
          identifier: '${identifier}_edit',
          child: TextButton.icon(
            key: Key('${identifier}_edit'),
            onPressed: onEdit,
            icon: const Icon(Icons.edit_outlined, size: 18),
            label: Text(LocaleKeys.common_words_edit.tr()),
          ),
        ),
        Semantics(
          identifier: '${identifier}_delete',
          child: TextButton.icon(
            key: Key('${identifier}_delete'),
            style: danger,
            onPressed: onDeleteMetric,
            icon: const Icon(Icons.delete_outline_rounded, size: 18),
            label: Text(
              LocaleKeys.features_health_edit_deleteMetric.tr(
                namedArgs: {'metric': metric},
              ),
            ),
          ),
        ),
        Semantics(
          identifier: '${identifier}_delete_day',
          child: TextButton.icon(
            key: Key('${identifier}_delete_day'),
            style: danger,
            onPressed: onDeleteDay,
            icon: const Icon(Icons.event_busy_outlined, size: 18),
            label: Text(LocaleKeys.features_health_edit_deleteDay.tr()),
          ),
        ),
      ],
    );
  }
}
