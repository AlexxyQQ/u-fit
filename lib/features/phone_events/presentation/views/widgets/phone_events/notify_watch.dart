import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../core/presentation/presentation_exports.dart';

class NotifyWatch extends StatelessWidget {
  const NotifyWatch({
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
    final theme = Theme.of(context);
    final small = theme.textTheme.labelSmall?.copyWith(
      color: WatchColors.ink,
      height: 1.25,
    );
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 116,
          height: 116,
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: WatchColors.screen,
            border: Border.all(color: WatchColors.rim, width: 6),
          ),
          child: messages
              ? FittedBox(
                  fit: BoxFit.scaleDown,
                  child: SizedBox(
                    width: 80,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 2,
                      children: [
                        const Icon(
                          Icons.chat_bubble_outline_rounded,
                          size: 18,
                          color: WatchColors.good,
                        ),
                        Text(
                          LocaleKeys.features_phoneEvents_hero_sender.tr(),
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontSize: 15,
                            color: WatchColors.ink,
                          ),
                        ),
                        if (!senderOnly)
                          Text(
                            LocaleKeys.features_phoneEvents_hero_sample.tr(),
                            textAlign: TextAlign.center,
                            style: small,
                          ),
                      ],
                    ),
                  ),
                )
              : const Icon(
                  Icons.notifications_off_outlined,
                  size: 28,
                  color: WatchColors.rim,
                ),
        ),
        Positioned(
          right: -10,
          bottom: -4,
          child: ToggleMark(
            on: calls,
            icon: calls ? Icons.call_outlined : Icons.phone_disabled_outlined,
            size: 30,
          ),
        ),
      ],
    );
  }
}
