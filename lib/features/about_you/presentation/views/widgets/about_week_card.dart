import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../core/presentation/presentation_exports.dart';
import '../../models/about_row.dart';
import 'about_week_row.dart';

class AboutWeekCard extends StatelessWidget {
  const AboutWeekCard({required this.rows, super.key});

  final List<AboutRow> rows;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      key: const Key('about_week'),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.md,
          children: [
            Semantics(
              header: true,
              child: Text(
                LocaleKeys.features_aboutYou_week.tr(),
                style: theme.textTheme.titleSmall,
              ),
            ),
            for (final (index, row) in rows.indexed) ...[
              if (index > 0) const Divider(height: 1),
              AboutWeekRow(row: row),
            ],
          ],
        ),
      ),
    );
  }
}
