import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/enums/health_section.dart';

part 'health_edits_model.freezed.dart';
part 'health_edits_model.g.dart';

@freezed
abstract class HealthEditsModel with _$HealthEditsModel {
  const factory HealthEditsModel({
    @Default(<String, List<String>>{}) Map<String, List<String>> sections,
    @Default(<String>[]) List<String> deleted,
  }) = _HealthEditsModel;

  const HealthEditsModel._();

  factory HealthEditsModel.fromJson(Map<String, dynamic> json) =>
      _$HealthEditsModelFromJson(json);

  static String dayKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  bool isDeleted(DateTime date) => deleted.contains(dayKey(date));

  Set<HealthSection> lockedOn(DateTime date) => {
    for (final name in sections[dayKey(date)] ?? const <String>[])
      ...HealthSection.values.where((section) => section.name == name),
  };

  HealthEditsModel lock({
    required DateTime date,
    required HealthSection section,
  }) {
    final key = dayKey(date);
    return HealthEditsModel(
      sections: {
        ...sections,
        key: {...?sections[key], section.name}.toList(),
      },
      deleted: [
        for (final day in deleted)
          if (day != key) day,
      ],
    );
  }

  HealthEditsModel erase({required DateTime date}) {
    final key = dayKey(date);
    return HealthEditsModel(
      sections: {
        for (final entry in sections.entries)
          if (entry.key != key) entry.key: entry.value,
      },
      deleted: {...deleted, key}.toList(),
    );
  }

  HealthEditsModel since({required DateTime date}) {
    final oldest = dayKey(date);
    return HealthEditsModel(
      sections: {
        for (final entry in sections.entries)
          if (entry.key.compareTo(oldest) >= 0) entry.key: entry.value,
      },
      deleted: [
        for (final day in deleted)
          if (day.compareTo(oldest) >= 0) day,
      ],
    );
  }
}
