part of 'watch_faces_bloc.dart';

class WatchFacesState extends Equatable {
  const WatchFacesState({
    this.session = const WatchSessionState(),
    this.overview,
    this.companionSlots = const [],
    this.isLoading = false,
    this.uploadProgress,
    this.notice,
    this.noticeCount = 0,
  });

  static const int knownSlots = 7;

  final WatchSessionState session;
  final WatchFaceOverview? overview;
  final List<CompanionFaceSlot> companionSlots;
  final bool isLoading;
  final double? uploadProgress;
  final WatchFacesNotice? notice;
  final int noticeCount;

  bool get isUploading => uploadProgress != null;

  ProgressFillStatus get applyStatus {
    if (isUploading) {
      return ProgressFillStatus.busy;
    }
    return switch (notice) {
      WatchFacesNotice.customApplied ||
      WatchFacesNotice.uploadDone => ProgressFillStatus.done,
      WatchFacesNotice.failed => ProgressFillStatus.failed,
      _ => ProgressFillStatus.idle,
    };
  }

  bool get isReady => session.phase.isReady;

  bool get canAct => isReady && !isLoading && !isUploading;

  bool get canUploadPhoto => canAct && (overview?.layout?.isSupported ?? false);

  bool get supportsCustomFace =>
      overview?.storage?.templateIds.contains(88) ?? false;

  int? get freeSlot {
    for (var slot = 1; slot <= knownSlots; slot++) {
      if (companionSlots.every((saved) => saved.slot != slot)) {
        return slot;
      }
    }
    return null;
  }

  bool isOnWatch({required CompanionFaceSlot saved}) =>
      isReady &&
      overview?.currentSlot == knownSlots &&
      overview?.storage?.activeFaceId == saved.faceId;

  List<int> get slots {
    final current = overview?.currentSlot;
    if (current == null) {
      return const [];
    }
    return List.generate(max(knownSlots, current), (index) => index + 1);
  }

  WatchFacesState copyWith({
    WatchSessionState? session,
    WatchFaceOverview? Function()? overview,
    bool? isLoading,
    List<CompanionFaceSlot>? companionSlots,
    double? Function()? uploadProgress,
  }) => WatchFacesState(
    session: session ?? this.session,
    companionSlots: companionSlots ?? this.companionSlots,
    overview: overview == null ? this.overview : overview(),
    isLoading: isLoading ?? this.isLoading,
    uploadProgress: uploadProgress == null
        ? this.uploadProgress
        : uploadProgress(),
    notice: notice,
    noticeCount: noticeCount,
  );

  WatchFacesState notified({required WatchFacesNotice result}) =>
      WatchFacesState(
        session: session,
        companionSlots: companionSlots,
        overview: overview,
        notice: result,
        noticeCount: noticeCount + 1,
      );

  @override
  List<Object?> get props => [
    session,
    overview,
    companionSlots,
    isLoading,
    uploadProgress,
    notice,
    noticeCount,
  ];
}
