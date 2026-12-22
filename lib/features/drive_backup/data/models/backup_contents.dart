import 'package:freezed_annotation/freezed_annotation.dart';

part 'backup_contents.freezed.dart';
part 'backup_contents.g.dart';

@freezed
abstract class BackupContents with _$BackupContents {
  const factory BackupContents({
    required Map<String, Object> preferences,
    required Map<String, String> faceSlots,
    required Map<String, String> records,
  }) = _BackupContents;

  factory BackupContents.fromJson(Map<String, dynamic> json) =>
      _$BackupContentsFromJson(json);
}
