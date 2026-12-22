import 'dart:ui' show Color;

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../domain/entities/companion_face_slot.dart';
import '../../domain/entities/face_design.dart';
import '../../domain/enums/face_fill.dart';
import '../../domain/usecases/load_companion_face_slots_use_case.dart';
import '../../domain/usecases/pick_face_design_photo_use_case.dart';
import '../enums/face_part.dart';
import '../enums/face_preset.dart';
import 'watch_faces_bloc.dart';

part 'face_designer_state.dart';

@injectable
class FaceDesignerCubit extends Cubit<FaceDesignerState> {
  FaceDesignerCubit({
    required LoadCompanionFaceSlotsUseCase loadSlots,
    required PickFaceDesignPhotoUseCase pickPhoto,
    @ignoreParam DateTime Function()? now,
  }) : _loadSlots = loadSlots,
       _pickPhoto = pickPhoto,
       _now = now ?? DateTime.now,
       super(const FaceDesignerState());

  static const int historyLimit = 30;
  static const Duration burst = Duration(milliseconds: 800);

  final LoadCompanionFaceSlotsUseCase _loadSlots;
  final PickFaceDesignPhotoUseCase _pickPhoto;
  final DateTime Function() _now;
  String? _lastField;
  DateTime? _lastAt;

  Future<void> open({int? slot}) async {
    if (slot == null) {
      return;
    }
    final result = await _loadSlots();
    if (isClosed || state.history.isNotEmpty) {
      return;
    }
    result.fold((_) => emit(state.copyWith(errors: state.errors + 1)), (slots) {
      for (final saved in slots) {
        final design = saved.design;
        if (saved.slot == slot && design != null) {
          emit(state.copyWith(design: design, slot: () => slot));
        }
      }
    });
  }

  /// Remembers which saved design this now is, without an undo step.
  void adopt({required FaceDesign design, required int? slot}) =>
      emit(state.copyWith(design: design, slot: () => slot));

  /// The save to send for the current design, or null when all slots are used.
  WatchFacesDesignSaved? prepareSave({
    required WatchFacesState faces,
    required Color accent,
    bool apply = false,
  }) {
    final plan = state.plan(
      saved: faces.companionSlots,
      freeSlot: faces.freeSlot,
    );
    final slot = plan.slot;
    if (slot == null) {
      return null;
    }
    adopt(design: plan.design, slot: slot);
    return WatchFacesDesignSaved(
      design: plan.design,
      accent: accent,
      slot: slot,
      apply: apply,
    );
  }

  void selectPart(FacePart part) => emit(state.copyWith(part: part));

  void edit({required String field, required FaceDesign design}) {
    if (design == state.design) {
      return;
    }
    final at = _now();
    final last = _lastAt;
    final sameStep =
        field == _lastField && last != null && at.difference(last) <= burst;
    _lastField = field;
    _lastAt = at;
    final preset = state.preset;
    emit(
      state.copyWith(
        design: design,
        preset: () => null,
        history: sameStep ? null : state.remembered,
        copiedFrom: preset == null ? null : state.design.name,
        copies: preset == null ? null : state.copies + 1,
      ),
    );
  }

  void reset() => edit(
    field: 'reset_${state.part.name}',
    design: state.part.reset(design: state.design),
  );

  void startFrom({required FacePreset preset, required String name}) => _start(
    design: preset.design.copyWith(name: name),
    preset: preset,
  );

  void startFromDesign({required FaceDesign design, required String name}) =>
      _start(design: design.copyWith(name: name));

  void _start({required FaceDesign design, FacePreset? preset}) {
    _lastField = null;
    emit(
      state.copyWith(
        design: design,
        preset: () => preset,
        slot: () => null,
        history: design == state.design ? null : state.remembered,
      ),
    );
  }

  void undo() {
    if (state.history.isEmpty) {
      return;
    }
    final step = state.history.last;
    _lastField = null;
    emit(
      state.copyWith(
        design: step.design,
        slot: () => step.slot,
        preset: () => step.preset,
        history: state.history.sublist(0, state.history.length - 1),
      ),
    );
  }

  Future<void> pickPhoto() async {
    final result = await _pickPhoto();
    if (isClosed) {
      return;
    }
    result.fold((_) => emit(state.copyWith(errors: state.errors + 1)), (photo) {
      if (photo != null) {
        final design = state.design;
        edit(
          field: 'photo',
          design: design.copyWith(
            background: design.background.copyWith(
              fill: FaceFill.photo,
              photo: photo,
            ),
          ),
        );
      }
    });
  }
}
