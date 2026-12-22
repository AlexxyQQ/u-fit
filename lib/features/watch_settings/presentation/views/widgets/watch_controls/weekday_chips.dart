import 'package:flutter/material.dart';

/// Weekday picker over a bit mask whose lowest bit is Sunday.
class WeekdayChips extends StatelessWidget {
  const WeekdayChips({required this.mask, required this.onChanged, super.key});

  final int mask;
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) {
    final names = MaterialLocalizations.of(context).narrowWeekdays;
    return Wrap(
      spacing: 4,
      children: [
        for (var day = 0; day < 7; day++)
          FilterChip(
            key: Key('weekday_$day'),
            label: Text(names[day]),
            selected: mask & (1 << day) != 0,
            onSelected: onChanged == null
                ? null
                : (_) => onChanged!(mask ^ (1 << day)),
          ),
      ],
    );
  }
}
