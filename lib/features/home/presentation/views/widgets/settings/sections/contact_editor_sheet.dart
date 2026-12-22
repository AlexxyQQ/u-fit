import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../../core/presentation/presentation_exports.dart';
import '../../../../../../../core/services/watch_link/domain/entities/watch_contact.dart';
import '../widgets_exports.dart';

final _numberPattern = RegExp(r'^\+?[0-9 \-]{3,}$');

/// Edits one contact; [onDelete] is null for a new one.
class ContactEditorSheet extends StatefulWidget {
  const ContactEditorSheet({
    required this.contact,
    required this.onSave,
    this.onDelete,
    super.key,
  });

  final WatchContact contact;
  final ValueChanged<WatchContact> onSave;
  final VoidCallback? onDelete;

  @override
  State<ContactEditorSheet> createState() => _ContactEditorSheetState();
}

class _ContactEditorSheetState extends State<ContactEditorSheet> {
  late final TextEditingController _name = TextEditingController(
    text: widget.contact.name,
  );
  late final TextEditingController _number = TextEditingController(
    text: widget.contact.number,
  );

  bool get _valid =>
      _name.text.trim().isNotEmpty &&
      _numberPattern.hasMatch(_number.text.trim());

  @override
  void dispose() {
    _name.dispose();
    _number.dispose();
    super.dispose();
  }

  void _save() {
    widget.onSave(
      WatchContact(
        id: widget.contact.id,
        name: _name.text.trim(),
        number: _number.text.trim(),
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isNew = widget.onDelete == null;
    return AppBottomSheet(
      title: isNew
          ? LocaleKeys.features_home_contactsSection_newTitle.tr()
          : LocaleKeys.features_home_contactsSection_editTitle.tr(),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(LocaleKeys.features_watchControls_cancel.tr()),
        ),
        ListenableBuilder(
          listenable: Listenable.merge([_name, _number]),
          builder: (context, _) => FilledButton(
            key: const Key('settings_contact_save'),
            onPressed: _valid ? _save : null,
            child: Text(LocaleKeys.features_watchControls_save.tr()),
          ),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          TextField(
            key: const Key('settings_contact_name'),
            controller: _name,
            maxLength: 19,
            decoration: InputDecoration(
              labelText: LocaleKeys.features_home_contactsSection_name.tr(),
            ),
          ),
          TextField(
            key: const Key('settings_contact_number'),
            controller: _number,
            maxLength: 19,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(
              labelText: LocaleKeys.features_home_contactsSection_number.tr(),
              helperText: LocaleKeys.features_home_contactsSection_numberHint
                  .tr(),
            ),
          ),
          if (!isNew)
            SettingsPillButton(
              identifier: 'settings_contact_delete',
              label: LocaleKeys.features_home_contactsSection_remove.tr(),
              danger: true,
              wide: true,
              onPressed: () {
                widget.onDelete!();
                Navigator.of(context).pop();
              },
            ),
        ],
      ),
    );
  }
}
