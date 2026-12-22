import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../../domain/entities/phone_event_entry.dart';
import '../../../../domain/enums/delivery_status.dart';
import '../../../../domain/enums/phone_event_kind.dart';
import '../../../enums/delivery_status_content.dart';
import '../../../enums/phone_event_kind_content.dart';

class PhoneEventTile extends StatelessWidget {
  const PhoneEventTile({required this.entry, super.key});

  final PhoneEventEntry entry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final sent = entry.delivery == DeliveryStatus.forwarded;
    final message = entry.kind == PhoneEventKind.notification;
    final small = theme.textTheme.labelSmall?.copyWith(
      fontSize: 11.5,
      color: scheme.onSurfaceVariant,
    );
    final time = TimeOfDay.fromDateTime(entry.at).format(context);
    return MergeSemantics(
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            spacing: AppSpacing.md,
            children: [
              IconBadge(
                icon: message
                    ? Icons.chat_bubble_outline_rounded
                    : Icons.call_outlined,
                tint: message ? scheme.secondary : scheme.tertiary,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.title.isEmpty
                          ? LocaleKeys.features_phoneEvents_unknownCaller.tr()
                          : entry.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '${entry.kind.source(appName: entry.appName)} · $time',
                      style: small,
                    ),
                  ],
                ),
              ),
              Semantics(
                label: entry.delivery.title,
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: sent
                        ? scheme.tertiary
                        : scheme.surfaceContainerHighest,
                  ),
                  child: Icon(
                    sent ? Icons.check_rounded : Icons.close_rounded,
                    size: 14,
                    color: sent ? scheme.onTertiary : scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
