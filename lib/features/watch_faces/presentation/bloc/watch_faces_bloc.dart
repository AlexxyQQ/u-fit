import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' show Color;

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/presentation/design/enums/progress_fill_status.dart';
import '../../../../core/services/watch_link/domain/entities/watch_photo_layout.dart';
import '../../../../core/services/watch_link/domain/entities/watch_session_state.dart';
import '../../../watch_connection/domain/usecases/observe_watch_session_use_case.dart';
import '../../domain/entities/companion_face_slot.dart';
import '../../domain/entities/face_design.dart';
import '../../domain/entities/prepared_photo.dart';
import '../../domain/entities/watch_face_overview.dart';
import '../../domain/usecases/cancel_face_upload_use_case.dart';
import '../../domain/usecases/compile_custom_face_use_case.dart';
import '../../domain/usecases/delete_companion_face_slot_use_case.dart';
import '../../domain/usecases/install_custom_face_use_case.dart';
import '../../domain/usecases/load_companion_face_slots_use_case.dart';
import '../../domain/usecases/load_watch_faces_use_case.dart';
import '../../domain/usecases/pick_face_file_use_case.dart';
import '../../domain/usecases/pick_face_photo_use_case.dart';
import '../../domain/usecases/save_face_design_use_case.dart';
import '../../domain/usecases/select_watch_face_use_case.dart';
import '../../domain/usecases/set_photo_style_use_case.dart';
import '../../domain/usecases/upload_face_file_use_case.dart';
import '../../domain/usecases/upload_photo_face_use_case.dart';
import '../enums/watch_faces_notice.dart';
import '../rendering/face_design_renderer.dart';

part 'watch_faces_event.dart';
part 'watch_faces_state.dart';

@injectable
class WatchFacesBloc extends Bloc<WatchFacesEvent, WatchFacesState> {
  WatchFacesBloc({
    required ObserveWatchSessionUseCase observeSession,
    required LoadWatchFacesUseCase loadFaces,
    required SelectWatchFaceUseCase selectFace,
    required SetPhotoStyleUseCase setPhotoStyle,
    required PickFaceFileUseCase pickFile,
    required PickFacePhotoUseCase pickPhoto,
    required UploadFaceFileUseCase uploadFile,
    required UploadPhotoFaceUseCase uploadPhoto,
    required CancelFaceUploadUseCase cancelUpload,
    required InstallCustomFaceUseCase installCustomFace,
    required LoadCompanionFaceSlotsUseCase loadCompanionSlots,
    required DeleteCompanionFaceSlotUseCase deleteCompanionSlot,
    required CompileCustomFaceUseCase compileFace,
    required SaveFaceDesignUseCase saveDesign,
  }) : _observeSession = observeSession,
       _loadFaces = loadFaces,
       _selectFace = selectFace,
       _setPhotoStyle = setPhotoStyle,
       _pickFile = pickFile,
       _pickPhoto = pickPhoto,
       _uploadFile = uploadFile,
       _uploadPhoto = uploadPhoto,
       _cancelUpload = cancelUpload,
       _installCustomFace = installCustomFace,
       _loadCompanionSlots = loadCompanionSlots,
       _deleteCompanionSlot = deleteCompanionSlot,
       _compileFace = compileFace,
       _saveDesign = saveDesign,
       super(const WatchFacesState()) {
    on<WatchFacesStarted>(_onStarted, transformer: restartable());
    on<WatchFacesCompanionSlotsRefreshed>(
      _onCompanionSlotsRefreshed,
      transformer: droppable(),
    );
    on<WatchFacesCompanionSlotApplied>(
      _onCompanionSlotApplied,
      transformer: droppable(),
    );
    on<WatchFacesCompanionSlotDeleted>(
      _onCompanionSlotDeleted,
      transformer: sequential(),
    );
    on<WatchFacesDesignSaved>(_onDesignSaved, transformer: droppable());
    on<WatchFacesRefreshed>(_onRefreshed, transformer: droppable());
    on<WatchFacesSlotSelected>(_onSlotSelected, transformer: droppable());
    on<WatchFacesPhotoStyleChanged>(
      _onPhotoStyleChanged,
      transformer: droppable(),
    );
    on<WatchFacesUploadEvent>(_onUpload, transformer: droppable());
    on<WatchFacesUploadCancelled>((_, _) => _cancelUpload());
  }

  final ObserveWatchSessionUseCase _observeSession;
  final LoadWatchFacesUseCase _loadFaces;
  final SelectWatchFaceUseCase _selectFace;
  final SetPhotoStyleUseCase _setPhotoStyle;
  final PickFaceFileUseCase _pickFile;
  final PickFacePhotoUseCase _pickPhoto;
  final UploadFaceFileUseCase _uploadFile;
  final UploadPhotoFaceUseCase _uploadPhoto;
  final CancelFaceUploadUseCase _cancelUpload;
  final InstallCustomFaceUseCase _installCustomFace;
  final LoadCompanionFaceSlotsUseCase _loadCompanionSlots;
  final DeleteCompanionFaceSlotUseCase _deleteCompanionSlot;
  final CompileCustomFaceUseCase _compileFace;
  final SaveFaceDesignUseCase _saveDesign;

  @override
  Future<void> close() async {
    if (state.isUploading) {
      await _cancelUpload();
    }
    return super.close();
  }

  Future<void> _onStarted(
    WatchFacesStarted event,
    Emitter<WatchFacesState> emit,
  ) async {
    add(const WatchFacesCompanionSlotsRefreshed());
    await emit.forEach<WatchSessionState>(
      _observeSession(),
      onData: (session) {
        if (session.phase.isReady && !state.isReady) {
          add(const WatchFacesRefreshed());
        }
        return state.copyWith(session: session);
      },
    );
  }

  Future<void> _onCompanionSlotsRefreshed(
    WatchFacesCompanionSlotsRefreshed event,
    Emitter<WatchFacesState> emit,
  ) async {
    final result = await _loadCompanionSlots();
    result.fold(
      (_) => emit(state.notified(result: WatchFacesNotice.failed)),
      (slots) => emit(state.copyWith(companionSlots: slots)),
    );
  }

  void _onCompanionSlotApplied(
    WatchFacesCompanionSlotApplied event,
    Emitter<WatchFacesState> emit,
  ) {
    if (!state.canAct || !state.supportsCustomFace) {
      return;
    }
    final matches = state.companionSlots.where(
      (slot) => slot.slot == event.slot,
    );
    if (matches.isEmpty) {
      return;
    }
    final slot = matches.first;
    // Same install path as the designer's Apply, so progress and refresh match.
    add(
      WatchFacesCustomUploadRequested(bytes: slot.bytes, faceId: slot.faceId),
    );
  }

  Future<void> _onCompanionSlotDeleted(
    WatchFacesCompanionSlotDeleted event,
    Emitter<WatchFacesState> emit,
  ) async {
    final result = await _deleteCompanionSlot(slot: event.slot);
    result.fold(
      (_) => emit(state.notified(result: WatchFacesNotice.failed)),
      (_) => emit(
        state.copyWith(
          companionSlots: [
            for (final slot in state.companionSlots)
              if (slot.slot != event.slot) slot,
          ],
        ),
      ),
    );
  }

  Future<void> _onDesignSaved(
    WatchFacesDesignSaved event,
    Emitter<WatchFacesState> emit,
  ) async {
    final slot = event.slot ?? state.freeSlot;
    if (slot == null) {
      emit(state.notified(result: WatchFacesNotice.failed));
      return;
    }
    final Either<Failure, Uint8List> compiled;
    try {
      compiled = await _compileFace(
        pixels: await FaceDesignRenderer.render(
          design: event.design,
          accent: event.accent,
        ),
      );
    } on Object catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(state.notified(result: WatchFacesNotice.failed));
      return;
    }
    final bytes = compiled.toNullable();
    if (bytes == null) {
      emit(state.notified(result: WatchFacesNotice.failed));
      return;
    }
    final faceId = Random.secure().nextInt(0x7ffffffe) + 1;
    final saved = await _saveDesign(
      slot: slot,
      design: event.design,
      bytes: bytes,
      faceId: faceId,
    );
    if (saved.isLeft()) {
      emit(state.notified(result: WatchFacesNotice.failed));
      return;
    }
    emit(
      state.copyWith(
        companionSlots: [
          for (final other in state.companionSlots)
            if (other.slot != slot) other,
          CompanionFaceSlot(
            slot: slot,
            name: event.design.name,
            bytes: bytes,
            faceId: faceId,
            design: event.design,
          ),
        ]..sort((a, b) => a.slot.compareTo(b.slot)),
      ),
    );
    if (event.apply && state.canAct && state.supportsCustomFace) {
      add(WatchFacesCustomUploadRequested(bytes: bytes, faceId: faceId));
    }
  }

  Future<void> _onRefreshed(
    WatchFacesRefreshed event,
    Emitter<WatchFacesState> emit,
  ) async {
    if (!state.canAct) {
      return;
    }
    emit(state.copyWith(isLoading: true));
    final result = await _loadFaces();
    result.fold(
      (_) => emit(state.notified(result: WatchFacesNotice.failed)),
      (overview) =>
          emit(state.copyWith(isLoading: false, overview: () => overview)),
    );
  }

  Future<void> _onSlotSelected(
    WatchFacesSlotSelected event,
    Emitter<WatchFacesState> emit,
  ) async {
    final overview = state.overview;
    if (!state.canAct || overview == null) {
      return;
    }
    emit(state.copyWith(isLoading: true));
    final result = await _selectFace(slot: event.slot);
    result.fold(
      (_) => emit(state.notified(result: WatchFacesNotice.failed)),
      (current) => emit(
        state
            .copyWith(overview: () => overview.copyWith(currentSlot: current))
            .notified(
              result: current == event.slot
                  ? WatchFacesNotice.switched
                  : WatchFacesNotice.switchNotConfirmed,
            ),
      ),
    );
  }

  Future<void> _onPhotoStyleChanged(
    WatchFacesPhotoStyleChanged event,
    Emitter<WatchFacesState> emit,
  ) async {
    final overview = state.overview;
    if (!state.canAct || overview == null) {
      return;
    }
    emit(state.copyWith(isLoading: true));
    final result = await _setPhotoStyle(layout: event.layout);
    result.fold(
      (_) => emit(state.notified(result: WatchFacesNotice.failed)),
      (layout) => emit(
        state.copyWith(
          isLoading: false,
          overview: () => overview.copyWith(layout: layout),
        ),
      ),
    );
  }

  Future<void> _onUpload(
    WatchFacesUploadEvent event,
    Emitter<WatchFacesState> emit,
  ) async {
    if (!state.canAct) {
      return;
    }
    final Either<Failure, Stream<Either<Failure, double>>?> prepared;
    PreparedPhoto? uploadedPhoto;
    switch (event) {
      case WatchFacesCustomUploadRequested():
        prepared = Right(
          _installCustomFace(bytes: event.bytes, faceId: event.faceId),
        );
      case WatchFacesFileUploadRequested():
        prepared = (await _pickFile()).map(
          (file) => file == null ? null : _uploadFile(file: file),
        );
      case WatchFacesPhotoUploadRequested():
        final layout = state.overview?.layout;
        if (layout == null || !layout.isSupported) {
          return;
        }
        final picked = await _pickPhoto(layout: layout);
        uploadedPhoto = picked.toNullable();
        prepared = picked.map(
          (photo) =>
              photo == null ? null : _uploadPhoto(layout: layout, photo: photo),
        );
    }
    await prepared.fold(
      (_) async => emit(state.notified(result: WatchFacesNotice.failed)),
      (progress) async {
        if (progress != null) {
          await _follow(
            progress: progress,
            emit: emit,
            success: event is WatchFacesCustomUploadRequested
                ? WatchFacesNotice.customApplied
                : WatchFacesNotice.uploadDone,
            uploadedPhoto: uploadedPhoto,
          );
          if (event is WatchFacesCustomUploadRequested && !isClosed) {
            add(const WatchFacesRefreshed());
          }
        }
      },
    );
  }

  Future<void> _follow({
    required Stream<Either<Failure, double>> progress,
    required Emitter<WatchFacesState> emit,
    required WatchFacesNotice success,
    PreparedPhoto? uploadedPhoto,
  }) async {
    emit(state.copyWith(uploadProgress: () => 0));
    var result = success;
    await for (final step in progress) {
      step.fold(
        (failure) => result = failure.type == FailureType.cancelled
            ? WatchFacesNotice.uploadCancelled
            : WatchFacesNotice.failed,
        (value) => emit(state.copyWith(uploadProgress: () => value)),
      );
    }
    final next = uploadedPhoto != null && result == WatchFacesNotice.uploadDone
        ? state.copyWith(uploadedPhoto: () => uploadedPhoto)
        : state;
    emit(next.notified(result: result));
  }
}
