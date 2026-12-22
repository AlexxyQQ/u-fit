import 'package:flutter/material.dart';

import 'settings_seg_control.dart';

/// Mockup `.select-row`: label left, control right.
class SettingsSelectRow extends StatelessWidget {
  const SettingsSelectRow({
    required this.label,
    required this.trailing,
    this.identifier,
    this.segWidth = 168,
    super.key,
  });

  final String label;
  final Widget trailing;
  final String? identifier;
  final double segWidth;

  @override
  Widget build(BuildContext context) {
    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 52),
      child: Row(
        spacing: 10,
        children: [
          Expanded(
            child: Text(
              label,
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(fontSize: 13),
            ),
          ),
          // `.select-row .seg-control` is 168 wide in the mockup.
          if (trailing is SettingsSegControl)
            SizedBox(width: segWidth, child: trailing)
          else
            trailing,
        ],
      ),
    );
    final id = identifier;
    return id == null
        ? row
        : Semantics(
            identifier: id,
            container: true,
            child: KeyedSubtree(key: Key(id), child: row),
          );
  }
}
