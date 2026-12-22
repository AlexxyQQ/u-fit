import 'package:freezed_annotation/freezed_annotation.dart';

part 'remembered_watch.freezed.dart';

@freezed
abstract class RememberedWatch with _$RememberedWatch {
  const factory RememberedWatch({
    required String id,
    required String name,
    required bool autoReconnect,
  }) = _RememberedWatch;
}
