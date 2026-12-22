import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../core/presentation/presentation_exports.dart';
import '../../models/about_row.dart';

class AboutWeekRow extends StatelessWidget {
  const AboutWeekRow({required this.row, super.key});

  final AboutRow row;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final locale = Localizations.localeOf(context).toString();
    final action = row.action;
    final pill = BorderRadius.circular(AppRadius.pill);
    return MergeSemantics(
      child: Semantics(
        identifier: 'about_row_${row.metric.name}',
        hint: action == null
            ? LocaleKeys.features_aboutYou_onTarget.tr()
            : null,
        child: Row(
          key: Key('about_row_${row.metric.name}'),
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.md,
          children: [
            IconBadge(icon: row.metric.icon, tint: row.metric.tint(scheme)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.xs,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: AppSpacing.sm,
                    children: [
                      Text(row.metric.title, style: theme.textTheme.titleSmall),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: AppSpacing.sm,
                        children: [
                          Text(
                            row.value(locale: locale),
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          StatusMark(tone: row.tone),
                        ],
                      ),
                    ],
                  ),
                  ExcludeSemantics(
                    child: SizedBox(
                      height: 14,
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final width = constraints.maxWidth;
                          final from = row.at(row.low);
                          final to = row.at(row.high ?? row.ceiling);
                          return Stack(
                            children: [
                              Positioned(
                                left: 0,
                                right: 0,
                                top: 3,
                                height: 8,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: scheme.surfaceContainerHighest,
                                    borderRadius: pill,
                                  ),
                                ),
                              ),
                              Positioned(
                                left: width * from,
                                width: width * (to - from),
                                top: 3,
                                height: 8,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: scheme.tertiary.withValues(
                                      alpha: 0.45,
                                    ),
                                    borderRadius: pill,
                                  ),
                                ),
                              ),
                              Positioned(
                                left: (width - 4) * row.at(row.average),
                                width: 4,
                                top: 0,
                                height: 14,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: scheme.onSurface,
                                    borderRadius: pill,
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                  if (action != null)
                    Text(action, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
