import 'package:flutter/material.dart';

import '../../../../../../core/presentation/presentation_exports.dart';

/// Mockup `.hw-setting-row` with the pill switch.
class SettingsSwitchRow extends StatelessWidget {
  const SettingsSwitchRow({
    required this.identifier,
    required this.title,
    required this.value,
    required this.onChanged,
    this.detail,
    super.key,
  });

  final String identifier;
  final String title;
  final String? detail;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final change = onChanged;
    return Semantics(
      identifier: identifier,
      toggled: value,
      enabled: change != null,
      child: InkWell(
        key: Key(identifier),
        onTap: change == null ? null : () => change(!value),
        child: Opacity(
          opacity: change == null ? 0.45 : 1,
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
                  SettingsPillSwitch(on: value),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Bold title with an optional muted detail, shared by the row widgets.
class SettingsRowText extends StatelessWidget {
  const SettingsRowText({required this.title, this.detail, super.key});

  final String title;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final note = detail;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: theme.textTheme.titleSmall?.copyWith(fontSize: 13)),
        if (note != null)
          Text(
            note,
            style: theme.textTheme.bodySmall?.copyWith(
              fontSize: 11.5,
              height: 1.4,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}

/// Mockup `.pill-switch-track`.
class SettingsPillSwitch extends StatelessWidget {
  const SettingsPillSwitch({required this.on, super.key});

  final bool on;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: AnimatedContainer(
      duration: AppMotion.base,
      curve: AppMotion.detent,
      width: 42,
      height: 24,
      padding: const EdgeInsets.all(2),
      alignment: on ? Alignment.centerRight : Alignment.centerLeft,
      decoration: BoxDecoration(
        color: on ? TintColors.toggleOn : TintColors.toggleOff,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Container(
        width: 20,
        height: 20,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: TintColors.toggleThumb,
          boxShadow: [
            BoxShadow(
              color: Color(0x59000000),
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
      ),
    ),
  );
}
