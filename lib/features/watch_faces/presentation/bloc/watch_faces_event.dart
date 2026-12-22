part of 'watch_faces_bloc.dart';

sealed class WatchFacesEvent extends Equatable {
  const WatchFacesEvent();

  @override
  List<Object?> get props => [];
}

final class WatchFacesStarted extends WatchFacesEvent {
  const WatchFacesStarted();
}

final class WatchFacesRefreshed extends WatchFacesEvent {
  const WatchFacesRefreshed();
}

final class WatchFacesSlotSelected extends WatchFacesEvent {
  const WatchFacesSlotSelected(this.slot);

  final int slot;

  @override
  List<Object?> get props => [slot];
}

final class WatchFacesPhotoStyleChanged extends WatchFacesEvent {
  const WatchFacesPhotoStyleChanged(this.layout);

  final WatchPhotoLayout layout;

  @override
  List<Object?> get props => [layout];
}

sealed class WatchFacesUploadEvent extends WatchFacesEvent {
  const WatchFacesUploadEvent();
}

final class WatchFacesFileUploadRequested extends WatchFacesUploadEvent {
  const WatchFacesFileUploadRequested();
}

final class WatchFacesPhotoUploadRequested extends WatchFacesUploadEvent {
  const WatchFacesPhotoUploadRequested();
}

final class WatchFacesCustomUploadRequested extends WatchFacesUploadEvent {
  const WatchFacesCustomUploadRequested({
    required this.bytes,
    required this.faceId,
  });

  final Uint8List bytes;
  final int faceId;

  @override
  List<Object?> get props => [bytes, faceId];
}

final class WatchFacesUploadCancelled extends WatchFacesEvent {
  const WatchFacesUploadCancelled();
}

final class WatchFacesCompanionSlotsRefreshed extends WatchFacesEvent {
  const WatchFacesCompanionSlotsRefreshed();
}

final class WatchFacesCompanionSlotApplied extends WatchFacesEvent {
  const WatchFacesCompanionSlotApplied(this.slot);
  final int slot;
  @override
  List<Object?> get props => [slot];
}

final class WatchFacesCompanionSlotDeleted extends WatchFacesEvent {
  const WatchFacesCompanionSlotDeleted(this.slot);

  final int slot;

  @override
  List<Object?> get props => [slot];
}

final class WatchFacesDesignSaved extends WatchFacesEvent {
  const WatchFacesDesignSaved({
    required this.design,
    required this.accent,
    this.slot,
    this.apply = false,
  });

  final FaceDesign design;
  final Color accent;
  final int? slot;
  final bool apply;

  @override
  List<Object?> get props => [design, accent, slot, apply];
}
