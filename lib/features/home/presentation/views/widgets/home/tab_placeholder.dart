import 'package:flutter/material.dart';

import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../enums/dashboard_tab.dart';
import 'dashboard_link_list.dart';
import 'page_head.dart';
import 'placeholder_card.dart';

class TabPlaceholder extends StatelessWidget {
  const TabPlaceholder({required this.tab, this.footer, super.key});

  final DashboardTab tab;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    Localizations.localeOf(context);
    final extra = footer;
    return AppContent(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.lg,
          AppSpacing.xl,
          TabDock.clearance,
        ),
        children: [
          PageHead(
            identifier: tab.titleIdentifier,
            kicker: tab.kicker,
            title: tab.title,
          ),
          const SizedBox(height: AppSpacing.lg),
          PlaceholderCard(message: tab.placeholderMessage),
          if (tab.links.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.lg),
            DashboardLinkList(links: tab.links),
          ],
          if (extra != null) ...[const SizedBox(height: AppSpacing.lg), extra],
        ],
      ),
    );
  }
}
