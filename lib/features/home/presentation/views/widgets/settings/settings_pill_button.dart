import 'package:flutter/material.dart';

import '../../../../../../core/presentation/presentation_exports.dart';

/// Mockup `.glass-pill-btn` (`.wide-btn`, `.danger`).
class SettingsPillButton extends StatelessWidget {
  const SettingsPillButton({
    required this.identifier,
    required this.label,
    required this.onPressed,
    this.danger = false,
    this.wide = false,
    super.key,
  });

  final String identifier;
  final String label;
  final VoidCallback? onPressed;
  final bool danger;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final style = OutlinedButton.styleFrom(
      minimumSize: Size(wide ? double.infinity : 0, wide ? 40 : 36),
      padding: const EdgeInsets.symmetric(horizontal: 13),
      shape: const StadiumBorder(),
      textStyle: Theme.of(
        context,
      ).textTheme.labelMedium?.copyWith(fontSize: 11.5, fontWeight: FontWeight.w600),
      foregroundColor: danger ? scheme.onError : scheme.onSurface,
      backgroundColor: danger ? scheme.error : scheme.surfaceContainer,
      side: BorderSide(color: danger ? scheme.error : scheme.outlineVariant),
    );
    final button = Semantics(
      identifier: identifier,
      button: true,
      child: Tactile(
        enabled: onPressed != null,
        child: OutlinedButton(
          key: Key(identifier),
          style: style,
          onPressed: onPressed,
          child: Text(label),
        ),
      ),
    );
    return wide
        ? Padding(
            // .wide-btn margin 8 on top of the 48 tap target around the 40 button.
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: button,
          )
        : button;
  }
}
