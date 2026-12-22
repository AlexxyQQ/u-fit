import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../core/presentation/presentation_exports.dart';

class AboutZonesCard extends StatelessWidget {
  const AboutZonesCard({required this.maxHeartRate, super.key});

  final int maxHeartRate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final edges = [
      for (final zone in HeartZone.values) (maxHeartRate * zone.share).round(),
    ];
    return Card(
      key: const Key('about_zones'),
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
                LocaleKeys.features_aboutYou_zones.tr(),
                style: theme.textTheme.titleSmall,
              ),
            ),
            LayoutBuilder(
              builder: (context, constraints) {
                final columns =
                    (constraints.maxWidth ~/
                            MediaQuery.textScalerOf(context).scale(52))
                        .clamp(1, HeartZone.values.length);
                final width =
                    (constraints.maxWidth - AppSpacing.xs * (columns - 1)) /
                    columns;
                return Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.md,
                  crossAxisAlignment: WrapCrossAlignment.end,
                  children: [
                    for (final (index, zone) in HeartZone.values.indexed)
                      SizedBox(
                        width: width,
                        child: MergeSemantics(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: double.infinity,
                                height: 12 + index * 7,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: zone.color(scheme),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                switch (zone) {
                                  HeartZone.warmUp =>
                                    LocaleKeys.features_aboutYou_zoneWarmUp,
                                  HeartZone.fatBurn =>
                                    LocaleKeys.features_aboutYou_zoneFatBurn,
                                  HeartZone.aerobic =>
                                    LocaleKeys.features_aboutYou_zoneAerobic,
                                  HeartZone.hard =>
                                    LocaleKeys.features_aboutYou_zoneHard,
                                  HeartZone.maximum =>
                                    LocaleKeys.features_aboutYou_zoneMaximum,
                                }.tr(),
                                textAlign: TextAlign.center,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                              Text(
                                switch (zone) {
                                  HeartZone.warmUp =>
                                    LocaleKeys.features_aboutYou_zoneBelow.tr(
                                      namedArgs: {'value': '${edges.first}'},
                                    ),
                                  HeartZone.maximum =>
                                    LocaleKeys.features_aboutYou_zoneFrom.tr(
                                      namedArgs: {
                                        'value': '${edges[index - 1]}',
                                      },
                                    ),
                                  _ =>
                                    LocaleKeys.features_aboutYou_zoneBetween.tr(
                                      namedArgs: {
                                        'low': '${edges[index - 1]}',
                                        'high': '${edges[index] - 1}',
                                      },
                                    ),
                                },
                                textAlign: TextAlign.center,
                                style: theme.textTheme.labelMedium,
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
