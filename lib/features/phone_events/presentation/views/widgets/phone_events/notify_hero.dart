import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../core/presentation/presentation_exports.dart';
import 'notify_lane.dart';
import 'notify_watch.dart';

class NotifyHero extends StatelessWidget {
  const NotifyHero({
    required this.messages,
    required this.calls,
    required this.senderOnly,
    super.key,
  });

  final bool messages;
  final bool calls;
  final bool senderOnly;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Localizations.localeOf(context);
    final messageLine = !messages
        ? LocaleKeys.features_phoneEvents_hero_messagesStay.tr()
        : senderOnly
        ? LocaleKeys.features_phoneEvents_hero_senderOnly.tr()
        : LocaleKeys.features_phoneEvents_hero_messagesReach.tr();
    final callLine =
        (calls
                ? LocaleKeys.features_phoneEvents_hero_callsReach
                : LocaleKeys.features_phoneEvents_hero_callsStay)
            .tr();
    return Semantics(
      container: true,
      image: true,
      label: '$messageLine $callLine',
      excludeSemantics: true,
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            spacing: 14,
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 14,
                  children: [
                    NotifyLane(
                      on: messages,
                      icon: Icons.chat_bubble_outline_rounded,
                      tint: scheme.secondary,
                    ),
                    NotifyLane(
                      on: calls,
                      icon: Icons.call_outlined,
                      tint: scheme.tertiary,
                    ),
                  ],
                ),
              ),
              NotifyWatch(
                messages: messages,
                calls: calls,
                senderOnly: senderOnly,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
