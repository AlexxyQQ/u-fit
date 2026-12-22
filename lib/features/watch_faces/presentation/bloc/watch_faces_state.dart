part of 'watch_faces_bloc.dart';

class WatchFacesState extends Equatable {
  const WatchFacesState({
    this.session = const WatchSessionState(),
    this.overview,
    this.companionSlots = const [],
    this.uploadedPhoto,
    this.isLoading = false,
    this.uploadProgress,
    this.notice,
    this.noticeCount = 0,
  });

  static const int knownSlots = 7;

  static const WatchPhotoLayout defaultPhotoLayout = WatchPhotoLayout(
    timePosition: 1,
    topContent: 1,
    bottomContent: 4,
    textColor: 0xffff,
    pictureMd5: '',
    width: 0,
    height: 0,
    thumbWidth: 0,
    thumbHeight: 0,
    compression: 0,
  );

  final WatchSessionState session;
  final WatchFaceOverview? overview;
  final List<CompanionFaceSlot> companionSlots;
  final PreparedPhoto? uploadedPhoto;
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

  WatchPhotoLayout get photoLayout => overview?.layout ?? defaultPhotoLayout;

  FaceDesign get slot7Design {
    final activeId = overview?.storage?.activeFaceId;
    if (activeId != null) {
      for (final saved in companionSlots) {
        if (saved.faceId == activeId && saved.design != null) {
          return saved.design!;
        }
      }
    }
    for (final saved in companionSlots) {
      if (saved.slot == knownSlots && saved.design != null) {
        return saved.design!;
      }
    }
    for (final saved in companionSlots) {
      if (saved.design != null) {
        return saved.design!;
      }
    }
    return const FaceDesign();
  }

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
    PreparedPhoto? Function()? uploadedPhoto,
    double? Function()? uploadProgress,
  }) => WatchFacesState(
    session: session ?? this.session,
    companionSlots: companionSlots ?? this.companionSlots,
    overview: overview == null ? this.overview : overview(),
    uploadedPhoto: uploadedPhoto == null ? this.uploadedPhoto : uploadedPhoto(),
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
        uploadedPhoto: uploadedPhoto,
        notice: result,
        noticeCount: noticeCount + 1,
      );

  @override
  List<Object?> get props => [
    session,
    overview,
    companionSlots,
    uploadedPhoto,
    isLoading,
    uploadProgress,
    notice,
    noticeCount,
  ];
}
