import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../../../../core/services/watch_link/domain/entities/watch_contact.dart';
import '../../../bloc/watch_controls_bloc.dart';

class ContactsCard extends StatelessWidget {
  const ContactsCard({
    required this.contacts,
    required this.enabled,
    super.key,
  });

  final List<WatchContact> contacts;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<WatchControlsBloc>();
    final used = contacts.map((contact) => contact.id).toSet();
    final free = [
      for (var id = 0; id < WatchContact.maxCount; id++)
        if (!used.contains(id)) id,
    ];
    return Card(
      key: const Key('watch_controls_contacts'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                LocaleKeys.features_watchControls_contacts.tr(),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            Text(LocaleKeys.features_watchControls_contactsNote.tr()),
            for (final contact in contacts)
              ListTile(
                key: Key('watch_contact_${contact.id}'),
                contentPadding: EdgeInsets.zero,
                title: Text(contact.name),
                subtitle: Text(contact.number),
                trailing: IconButton(
                  tooltip: LocaleKeys.features_watchControls_delete.tr(),
                  icon: const Icon(Icons.delete_outline),
                  onPressed: enabled
                      ? () => bloc.add(WatchControlsContactDeleted(contact.id))
                      : null,
                ),
              ),
            TextButton.icon(
              key: const Key('watch_contact_add'),
              icon: const Icon(Icons.person_add_alt),
              label: Text(LocaleKeys.features_watchControls_addContact.tr()),
              onPressed: enabled && free.isNotEmpty
                  ? () async {
                      final contact =
                          await ModalService.showPopup<WatchContact>(
                            context: context,
                            builder: (_) => _ContactDialog(id: free.first),
                          );
                      if (contact != null) {
                        bloc.add(WatchControlsContactSaved(contact));
                      }
                    }
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _ContactDialog extends StatefulWidget {
  const _ContactDialog({required this.id});

  final int id;

  @override
  State<_ContactDialog> createState() => _ContactDialogState();
}

class _ContactDialogState extends State<_ContactDialog> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _number = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _number.dispose();
    super.dispose();
  }

  void _save() {
    final name = _name.text.trim();
    final number = _number.text.trim();
    if (name.isEmpty || number.isEmpty) {
      return;
    }
    Navigator.of(
      context,
    ).pop(WatchContact(id: widget.id, name: name, number: number));
  }

  @override
  Widget build(BuildContext context) => AppPopupDialog(
    title: LocaleKeys.features_watchControls_addContact.tr(),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextField(
          key: const Key('watch_contact_name'),
          controller: _name,
          maxLength: 19,
          decoration: InputDecoration(
            labelText: LocaleKeys.features_watchControls_name.tr(),
          ),
        ),
        TextField(
          key: const Key('watch_contact_number'),
          controller: _number,
          maxLength: 19,
          keyboardType: TextInputType.phone,
          decoration: InputDecoration(
            labelText: LocaleKeys.features_watchControls_number.tr(),
          ),
        ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(LocaleKeys.features_watchControls_cancel.tr()),
      ),
      FilledButton(
        key: const Key('watch_contact_save'),
        onPressed: _save,
        child: Text(LocaleKeys.features_watchControls_save.tr()),
      ),
    ],
  );
}
