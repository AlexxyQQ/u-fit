import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../../core/presentation/presentation_exports.dart';
import '../../../../../../../core/services/watch_link/domain/entities/watch_alarm.dart';
import '../widgets_exports.dart';
import 'alarm_day_chips.dart';

/// Edits one alarm; [onDelete] is null for a new one.
class AlarmEditorSheet extends StatefulWidget {
  const AlarmEditorSheet({
    required this.alarm,
    required this.onSave,
    this.onDelete,
    super.key,
  });

  final WatchAlarm alarm;
  final ValueChanged<WatchAlarm> onSave;
  final VoidCallback? onDelete;

  @override
  State<AlarmEditorSheet> createState() => _AlarmEditorSheetState();
}

class _AlarmEditorSheetState extends State<AlarmEditorSheet> {
  late TimeOfDay _time = TimeOfDay(
    hour: widget.alarm.hour,
    minute: widget.alarm.minute,
  );
  late int _days = widget.alarm.days;

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked != null) {
      setState(() => _time = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isNew = widget.onDelete == null;
    return AppBottomSheet(
      title: isNew
          ? LocaleKeys.features_home_alarmsSection_newTitle.tr()
          : LocaleKeys.features_home_alarmsSection_editTitle.tr(),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(LocaleKeys.features_watchControls_cancel.tr()),
        ),
        FilledButton(
          key: const Key('settings_alarm_save'),
          onPressed: () {
            widget.onSave(
              widget.alarm.copyWith(
                hour: _time.hour,
                minute: _time.minute,
                days: _days,
              ),
            );
            Navigator.of(context).pop();
          },
          child: Text(LocaleKeys.features_watchControls_save.tr()),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          Text(
            LocaleKeys.features_home_alarmsSection_time.tr(),
            style: theme.textTheme.labelLarge,
          ),
          OutlinedButton(
            key: const Key('settings_alarm_time'),
            onPressed: _pickTime,
            child: Text(
              MaterialLocalizations.of(
                context,
              ).formatTimeOfDay(_time, alwaysUse24HourFormat: true),
              style: theme.textTheme.titleLarge?.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          Text(
            LocaleKeys.features_home_alarmsSection_repeat.tr(),
            style: theme.textTheme.labelLarge,
          ),
          SettingsDayChips(
            identifier: 'settings_alarm_edit',
            mask: _days,
            gap: 4,
            onChanged: (mask) => setState(() => _days = mask),
          ),
          Text(
            LocaleKeys.features_home_alarmsSection_repeatHint.tr(),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          if (!isNew)
            SettingsPillButton(
              identifier: 'settings_alarm_delete',
              label: LocaleKeys.features_home_alarmsSection_delete.tr(),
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
