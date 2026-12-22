import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../enums/dashboard_link.dart';

class DashboardLinkList extends StatelessWidget {
  const DashboardLinkList({required this.links, super.key});

  final List<DashboardLink> links;

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    clipBehavior: Clip.antiAlias,
    child: Column(
      children: [
        for (final (index, link) in links.indexed) ...[
          if (index > 0) const Divider(height: 1),
          Semantics(
            identifier: link.identifier,
            child: ListTile(
              key: Key(link.identifier),
              leading: Icon(link.icon),
              title: Text(link.title),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => unawaited(context.router.push(link.route)),
            ),
          ),
        ],
      ],
    ),
  );
}
