import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../core/services/watch_link/domain/enums/watch_option.dart';
import '../../../enums/watch_option_content.dart';
import 'weekday_chips.dart';

class WatchOptionCard extends StatelessWidget {
  const WatchOptionCard({
    required this.option,
    required this.values,
    required this.onChanged,
    super.key,
  });

  final WatchOption option;
  final List<int> values;

  /// Null while the watch cannot take a change.
  final ValueChanged<List<int>>? onChanged;

  @override
  Widget build(BuildContext context) {
    final content = option.content;
    return Card(
      key: Key('watch_option_${option.name}'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                content.title.tr(),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            for (final (index, field) in content.fields.indexed)
              _field(context: context, index: index, field: field),
          ],
        ),
      ),
    );
  }

  Widget _field({
    required BuildContext context,
    required int index,
    required WatchField field,
  }) {
    final value = values[index];
    final change = onChanged == null
        ? null
        : (int next) => onChanged!([...values]..[index] = next);
    final key = Key('watch_option_${option.name}_$index');
    switch (field.kind) {
      case WatchFieldKind.toggle:
        return SwitchListTile(
          key: key,
          contentPadding: EdgeInsets.zero,
          title: Text(field.label.tr()),
          value: value == 1,
          onChanged: change == null ? null : (on) => change(on ? 1 : 0),
        );
      case WatchFieldKind.time:
        final time = TimeOfDay(hour: value ~/ 60 % 24, minute: value % 60);
        return ListTile(
          key: key,
          contentPadding: EdgeInsets.zero,
          title: Text(field.label.tr()),
          trailing: Text(time.format(context)),
          enabled: change != null,
          onTap: () async {
            final picked = await showTimePicker(
              context: context,
              initialTime: time,
            );
            if (picked != null) {
              change?.call(picked.hour * 60 + picked.minute);
            }
          },
        );
      case WatchFieldKind.number:
      case WatchFieldKind.choice:
        final items = <int, String>{
          for (final entry in field.choices.entries)
            entry.key: entry.value.tr(),
          if (field.kind == WatchFieldKind.number)
            for (var n = field.min; n <= field.max; n += field.step)
              n: '${n + field.offset}',
        };
        // The watch may hold a value this list does not offer.
        items.putIfAbsent(value, () => '${value + field.offset}');
        final choices = items.keys.toList()..sort();
        return DropdownButtonFormField<int>(
          key: Key('watch_option_${option.name}_${index}_$value'),
          isExpanded: true,
          initialValue: value,
          decoration: InputDecoration(labelText: field.label.tr()),
          items: [
            for (final choice in choices)
              DropdownMenuItem(value: choice, child: Text(items[choice]!)),
          ],
          onChanged: change == null ? null : (next) => change(next!),
        );
      case WatchFieldKind.days:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(field.label.tr()),
            WeekdayChips(key: key, mask: value, onChanged: change),
          ],
        );
      case WatchFieldKind.flags:
        return Column(
          key: key,
          children: [
            for (final MapEntry(key: bit, value: name) in field.choices.entries)
              SwitchListTile(
                key: Key('watch_option_${option.name}_flag_$bit'),
                contentPadding: EdgeInsets.zero,
                title: Text(name.tr()),
                value: value & (1 << bit) != 0,
                onChanged: change == null
                    ? null
                    : (_) => change(value ^ (1 << bit)),
              ),
          ],
        );
    }
  }
}
