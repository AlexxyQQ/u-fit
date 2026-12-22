import 'package:flutter/material.dart';

import '../../../../../../core/presentation/presentation_exports.dart';

class GroupTitle extends StatelessWidget {
  const GroupTitle({required this.title, this.action, super.key});

  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(
        left: 2,
        bottom: action == null ? AppSpacing.sm : 0,
      ),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: theme.textTheme.labelMedium?.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
          ?action,
        ],
      ),
    );
  }
}
