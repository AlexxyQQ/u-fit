import 'package:equatable/equatable.dart';

class WatchFaceStorage extends Equatable {
  const WatchFaceStorage({
    required this.activeFaceId,
    required this.maxBytes,
    this.templateIds = const [],
  });

  final int activeFaceId;
  final int maxBytes;
  final List<int> templateIds;

  @override
  List<Object?> get props => [activeFaceId, maxBytes, templateIds];
}
