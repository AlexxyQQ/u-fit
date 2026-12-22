import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../../core/presentation/presentation_exports.dart';
import '../../../../../../../core/services/watch_link/domain/entities/watch_contact.dart';
import '../../../../../../watch_connection/presentation/bloc/watch_connection_bloc.dart';
import '../../../../../../watch_settings/presentation/bloc/watch_controls_bloc.dart';
import '../widgets_exports.dart';
import 'contact_editor_sheet.dart';

class ContactsSettingsSection extends StatelessWidget {
  const ContactsSettingsSection({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<WatchControlsBloc>(
    create: (_) =>
        context.read<GetIt>()<WatchControlsBloc>()
          ..add(const WatchControlsStarted()),
    child: const _ContactsGroup(),
  );
}

class _ContactsGroup extends StatelessWidget {
  const _ContactsGroup();

  @override
  Widget build(BuildContext context) {
    final connected = context.watch<WatchConnectionBloc>().state.isReady;
    return BlocBuilder<WatchControlsBloc, WatchControlsState>(
      builder: (context, state) {
        final enabled = connected && state.ready;
        final contacts = state.contacts;
        final used = contacts.map((contact) => contact.id).toSet();
        final free = [
          for (var id = 0; id < WatchContact.maxCount; id++)
            if (!used.contains(id)) id,
        ];

        void edit(WatchContact contact, {required bool isNew}) {
          final bloc = context.read<WatchControlsBloc>();
          unawaited(
            ModalService.showSheet<void>(
              context: context,
              builder: (_) => ContactEditorSheet(
                contact: contact,
                onSave: (saved) => bloc.add(WatchControlsContactSaved(saved)),
                onDelete: isNew
                    ? null
                    : () => bloc.add(WatchControlsContactDeleted(contact.id)),
              ),
            ),
          );
        }

        final theme = Theme.of(context);
        return SettingsGroup(
          identifier: 'settings_group_contacts',
          title: LocaleKeys.features_home_settings_contacts_title.tr(),
          summary: LocaleKeys.features_home_settings_contacts_summary.tr(),
          children: [
            SettingsCard(
              children: [
                for (final contact in contacts)
                  Semantics(
                    identifier: 'settings_contact_${contact.id}',
                    label: LocaleKeys.features_home_contactsSection_edit.tr(
                      namedArgs: {'name': contact.name},
                    ),
                    button: true,
                    excludeSemantics: true,
                    child: InkWell(
                      key: Key('settings_contact_${contact.id}'),
                      onTap: enabled ? () => edit(contact, isNew: false) : null,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 52),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Row(
                            spacing: 8,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      contact.name,
                                      style: theme.textTheme.titleSmall
                                          ?.copyWith(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                    Text(
                                      contact.number,
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            fontSize: 11.5,
                                            color: theme
                                                .colorScheme
                                                .onSurfaceVariant,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                Icons.chevron_right_rounded,
                                size: 20,
                                color: theme.colorScheme.outline,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SettingsPillButton(
                      identifier: 'settings_contact_add',
                      wide: true,
                      label: free.isEmpty
                          ? LocaleKeys.features_home_contactsSection_full.tr(
                              namedArgs: {'count': '${WatchContact.maxCount}'},
                            )
                          : LocaleKeys.features_home_contactsSection_add.tr(),
                      onPressed: enabled && free.isNotEmpty
                          ? () => edit(
                              WatchContact(
                                id: free.first,
                                name: '',
                                number: '',
                              ),
                              isNew: true,
                            )
                          : null,
                    ),
                    SettingsFootNote(
                      LocaleKeys.features_home_settings_contacts_detail.tr(),
                    ),
                  ],
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
