import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart' show CupertinoSwitch;
import 'package:flutter/material.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../core/presentation/presentation_exports.dart';

class ForwardingSwitch extends StatelessWidget {
  const ForwardingSwitch({
    required this.identifier,
    required this.title,
    required this.value,
    required this.onChanged,
    this.icon,
    this.tint,
    this.semanticLabel,
    this.granted = true,
    this.missing,
    this.onAsk,
    super.key,
  });

  final String identifier;
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;
  final IconData? icon;
  final Color? tint;
  final String? semanticLabel;
  final bool granted;
  final String? missing;
  final VoidCallback? onAsk;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final note = granted ? null : missing;
    final glyph = icon;
    final shown = value && granted;
    void change(bool next) {
      FeedbackScope.cue(context, cue: FeedbackCue.detent);
      onChanged(next);
      if (!granted) {
        onAsk?.call();
      }
    }

    return MergeSemantics(
      child: Semantics(
        identifier: identifier,
        label: semanticLabel,
        child: InkWell(
          key: Key(identifier),
          onTap: () => change(!shown),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              child: Row(
                spacing: AppSpacing.md,
                children: [
                  if (glyph != null)
                    IconBadge(icon: glyph, tint: tint ?? scheme.primary),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ExcludeSemantics(
                          excluding: semanticLabel != null,
                          child: Text(title, style: theme.textTheme.titleSmall),
                        ),
                        if (note != null)
                          IconNote(
                            icon: Icons.lock_outline_rounded,
                            text: LocaleKeys
                                .features_phoneEvents_needsPermission
                                .tr(),
                            semanticLabel: note,
                          ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: 44,
                    height: 26,
                    child: FittedBox(
                      child: CupertinoSwitch(
                        value: shown,
                        activeTrackColor: scheme.tertiary,
                        onChanged: change,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
