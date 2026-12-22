import 'package:flutter/material.dart';

import 'settings_switch_row.dart';

/// Mockup `.hw-setting-row`: tappable with a chevron, or `.static` without.
class SettingsActionRow extends StatelessWidget {
  const SettingsActionRow({
    required this.identifier,
    required this.title,
    this.detail,
    this.onTap,
    super.key,
  });

  final String identifier;
  final String title;
  final String? detail;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    identifier: identifier,
    button: onTap != null,
    child: InkWell(
      key: Key(identifier),
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            spacing: 12,
            children: [
              Expanded(
                child: SettingsRowText(title: title, detail: detail),
              ),
              if (onTap != null)
                Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: Theme.of(context).colorScheme.outline,
                ),
            ],
          ),
        ),
      ),
    ),
  );
}
