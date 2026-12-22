import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/remembered_watch.dart';

part 'remembered_watch_model.freezed.dart';
part 'remembered_watch_model.g.dart';

@freezed
abstract class RememberedWatchModel with _$RememberedWatchModel {
  const factory RememberedWatchModel({
    required String id,
    @Default('') String name,
    @Default(true) bool autoReconnect,
  }) = _RememberedWatchModel;

  const RememberedWatchModel._();

  factory RememberedWatchModel.fromJson(Map<String, dynamic> json) =>
      _$RememberedWatchModelFromJson(json);

  RememberedWatch toEntity() =>
      RememberedWatch(id: id, name: name, autoReconnect: autoReconnect);
}
