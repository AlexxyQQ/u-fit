import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../core/services/watch_link/domain/entities/discovered_watch.dart';

class DiscoveredWatchTile extends StatelessWidget {
  const DiscoveredWatchTile({required this.watch, this.onTap, super.key});

  final DiscoveredWatch watch;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      identifier: 'watch_device_${watch.id}',
      child: ListTile(
        key: Key('watch_device_${watch.id}'),
        leading: Icon(watch.isCompatible ? Icons.watch : Icons.bluetooth),
        title: Text(
          watch.name.isEmpty
              ? LocaleKeys.features_watchConnection_unnamed.tr()
              : watch.name,
        ),
        subtitle: Text(watch.id),
        trailing: Text(
          watch.isBonded
              ? LocaleKeys.features_watchConnection_paired.tr()
              : LocaleKeys.features_watchConnection_signal.tr(
                  namedArgs: {'rssi': '${watch.rssi}'},
                ),
        ),
        onTap: onTap,
      ),
    );
  }
}
