import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../bloc/phone_events_bloc.dart';
import 'foot_note.dart';
import 'list_card.dart';

class AppRows extends StatelessWidget {
  const AppRows({required this.state, super.key});

  final PhoneEventsState state;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final muted = state.settings.mutedApps;
    final enabled = state.forwardsMessages;
    final apps = state.settings.apps.entries.toList()
      ..sort((a, b) => a.value.toLowerCase().compareTo(b.value.toLowerCase()));
    if (apps.isEmpty) {
      return ListCard(
        children: [
          FootNote(text: LocaleKeys.features_phoneEvents_appsEmpty.tr()),
        ],
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) => Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        children: [
          for (final app in apps)
            SizedBox(
              width: (constraints.maxWidth - AppSpacing.sm * 2) / 3,
              child: Opacity(
                opacity: !enabled && !muted.contains(app.key) ? 0.45 : 1,
                child: OptionTile(
                  identifier: 'phone_events_app_${app.key}',
                  icon: Icons.chat_bubble_outline_rounded,
                  tint: muted.contains(app.key)
                      ? scheme.onSurfaceVariant
                      : scheme.secondary,
                  title: app.value,
                  semanticLabel: app.value,
                  selected: !muted.contains(app.key),
                  minHeight: 88,
                  onTap: enabled
                      ? () => context.read<PhoneEventsBloc>().add(
                          PhoneEventsSettingsChanged(app: app.key),
                        )
                      : null,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
