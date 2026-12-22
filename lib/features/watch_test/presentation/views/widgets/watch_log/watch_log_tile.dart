import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../../../../core/services/watch_link/domain/entities/watch_log_entry.dart';
import '../../../enums/watch_log_kind_content.dart';

class WatchLogTile extends StatelessWidget {
  const WatchLogTile({required this.entry, this.last = false, super.key});

  final WatchLogEntry entry;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            spacing: 10,
            children: [
              Semantics(
                label: entry.kind.label,
                child: IconBadge(
                  icon: entry.kind.icon,
                  tint: entry.kind.tint(scheme),
                  size: 28,
                  iconSize: 15,
                ),
              ),
              Expanded(
                child: SelectableText(
                  entry.text,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontFamily: 'monospace',
                  ),
                ),
              ),
              Text(
                DateFormat('HH:mm:ss').format(entry.at),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          if (!last)
            Container(
              width: 2,
              height: 12,
              margin: const EdgeInsets.only(left: 13),
              color: scheme.outlineVariant,
            ),
        ],
      ),
    );
  }
}
