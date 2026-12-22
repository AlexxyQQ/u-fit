import 'package:flutter/material.dart';

import '../../../../../../core/presentation/presentation_exports.dart';

class StepLayout extends StatelessWidget {
  const StepLayout({
    required this.headline,
    required this.children,
    this.tag,
    this.spacing = AppSpacing.lg,
    super.key,
  });

  final String headline;
  final String? tag;
  final double spacing;

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final label = tag;
    return CustomScrollView(
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xl,
              vertical: AppSpacing.sm,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: spacing,
              children: [
                Row(
                  spacing: AppSpacing.sm,
                  children: [
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(
                          headline,
                          key: const Key('onboarding_headline'),
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                      ),
                    ),
                    if (label != null) TagPill(label: label),
                  ],
                ),
                ...children,
              ],
            ),
          ),
        ),
      ],
    );
  }
}
