import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../config/constants/gen/locale_keys.g.dart';
import '../design/app_spacing.dart';
import '../modals/app_bottom_sheet.dart';
import 'edit_field.dart';

class ValueEditSheet extends StatefulWidget {
  const ValueEditSheet({
    required this.identifier,
    required this.title,
    required this.fields,
    this.note,
    this.check,
    super.key,
  });

  final String identifier;
  final String title;
  final String? note;
  final List<EditField> fields;
  final String? Function(Map<String, int?> values)? check;

  @override
  State<ValueEditSheet> createState() => _ValueEditSheetState();
}

class _ValueEditSheetState extends State<ValueEditSheet> {
  late final Map<String, TextEditingController> _controllers = {
    for (final field in widget.fields)
      if (!field.time) field.id: TextEditingController(text: field.initialText),
  };
  late final Map<String, int?> _times = {
    for (final field in widget.fields)
      if (field.time) field.id: field.value,
  };
  final Map<String, String?> _errors = {};
  String? _formError;

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _pickTime(EditField field) async {
    final minutes = _times[field.id] ?? 0;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
    );
    if (picked != null && mounted) {
      setState(() => _times[field.id] = picked.hour * 60 + picked.minute);
    }
  }

  String _timeText(EditField field, MaterialLocalizations localizations) {
    final minutes = _times[field.id];
    return minutes == null
        ? LocaleKeys.common_edit_notSet.tr()
        : localizations.formatTimeOfDay(
            TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
          );
  }

  void _save() {
    final values = <String, int?>{};
    final errors = <String, String?>{};
    for (final field in widget.fields) {
      if (field.time) {
        values[field.id] = _times[field.id];
        continue;
      }
      final text = _controllers[field.id]!.text.trim();
      final parsed = field.parse(text);
      values[field.id] = parsed;
      if (text.isEmpty && field.optional) {
        continue;
      }
      if (parsed == null || parsed < field.min || parsed > field.max) {
        errors[field.id] = LocaleKeys.common_enterRange.tr(
          namedArgs: {
            'min': NumberFormat.decimalPattern().format(
              field.min / field.scale,
            ),
            'max': NumberFormat.decimalPattern().format(
              field.max / field.scale,
            ),
          },
        );
      }
    }
    final formError = errors.isEmpty ? widget.check?.call(values) : null;
    setState(() {
      _errors
        ..clear()
        ..addAll(errors);
      _formError = formError;
    });
    if (errors.isEmpty && formError == null) {
      Navigator.of(context).pop(values);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final materialLocalizations = MaterialLocalizations.of(context);
    return AppBottomSheet(
      title: widget.title,
      actions: [
        TextButton(
          key: Key('${widget.identifier}_cancel'),
          onPressed: () => Navigator.of(context).pop(),
          child: Text(LocaleKeys.common_words_cancel.tr()),
        ),
        Semantics(
          identifier: '${widget.identifier}_save',
          child: FilledButton(
            key: Key('${widget.identifier}_save'),
            onPressed: _save,
            child: Text(LocaleKeys.common_words_save.tr()),
          ),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          if (widget.note != null)
            Text(
              widget.note!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          for (final field in widget.fields)
            if (field.time)
              Row(
                spacing: AppSpacing.sm,
                children: [
                  Expanded(
                    child: Semantics(
                      identifier: '${widget.identifier}_${field.id}',
                      button: true,
                      child: OutlinedButton(
                        key: Key('${widget.identifier}_${field.id}'),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(56),
                          alignment: Alignment.centerLeft,
                        ),
                        onPressed: () => _pickTime(field),
                        child: Text(
                          '${field.label}: ${_timeText(field, materialLocalizations)}',
                        ),
                      ),
                    ),
                  ),
                  if (field.optional && _times[field.id] != null)
                    IconButton(
                      key: Key('${widget.identifier}_${field.id}_clear'),
                      tooltip: LocaleKeys.common_words_delete.tr(),
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => setState(() => _times[field.id] = null),
                    ),
                ],
              )
            else
              Semantics(
                identifier: '${widget.identifier}_${field.id}',
                child: TextField(
                  key: Key('${widget.identifier}_${field.id}'),
                  controller: _controllers[field.id],
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                  ],
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: field.label,
                    errorText: _errors[field.id],
                  ),
                ),
              ),
          if (_formError != null)
            Semantics(
              liveRegion: true,
              child: Text(
                _formError!,
                key: Key('${widget.identifier}_error'),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
