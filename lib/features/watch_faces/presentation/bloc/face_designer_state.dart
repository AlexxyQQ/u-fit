part of 'face_designer_cubit.dart';

typedef FaceDesignerStep = ({FaceDesign design, int? slot, FacePreset? preset});

class FaceDesignerState extends Equatable {
  const FaceDesignerState({
    this.design = const FaceDesign(),
    this.part = FacePart.start,
    this.slot,
    this.preset,
    this.history = const [],
    this.copiedFrom,
    this.copies = 0,
    this.errors = 0,
  });

  final FaceDesign design;
  final FacePart part;
  final int? slot;
  final FacePreset? preset;
  final List<FaceDesignerStep> history;
  final String? copiedFrom;
  final int copies;
  final int errors;

  bool get canUndo => history.isNotEmpty;

  bool get canReset => part.reset(design: design) != design;

  List<FaceDesignerStep> get remembered => [
    ...history.skip(history.length < FaceDesignerCubit.historyLimit ? 0 : 1),
    (design: design, slot: slot, preset: preset),
  ];

  /// The saved design this one is, by slot, or by being identical to one.
  CompanionFaceSlot? target({required List<CompanionFaceSlot> saved}) {
    for (final other in saved) {
      if (other.slot == slot) {
        return other;
      }
    }
    for (final other in saved) {
      if (other.design == design) {
        return other;
      }
    }
    return null;
  }

  /// What "Save on phone" writes: the slot being edited, else the first free
  /// one (null when full), and a name no other saved design uses.
  ({FaceDesign design, int? slot}) plan({
    required List<CompanionFaceSlot> saved,
    required int? freeSlot,
  }) {
    final own = target(saved: saved)?.slot;
    final base = design.name.trim().isEmpty
        ? const FaceDesign().name
        : design.name.trim();
    final taken = {
      for (final other in saved)
        if (other.slot != own) other.name,
    };
    var name = base;
    for (var copy = 2; taken.contains(name); copy++) {
      final suffix = ' $copy';
      final room = FaceDesign.maxNameLength - suffix.length;
      name = '${base.length > room ? base.substring(0, room) : base}$suffix';
    }
    return (design: design.copyWith(name: name), slot: own ?? freeSlot);
  }

  String freeName({
    required FacePreset preset,
    required String base,
    required List<CompanionFaceSlot> saved,
  }) {
    var name = base;
    for (var copy = 2; ; copy++) {
      final wanted = preset.design.copyWith(name: name);
      if (saved.every(
        (other) => other.name != name || other.design == wanted,
      )) {
        return name;
      }
      name = '$base $copy';
    }
  }

  FaceDesignerState copyWith({
    FaceDesign? design,
    FacePart? part,
    int? Function()? slot,
    FacePreset? Function()? preset,
    List<FaceDesignerStep>? history,
    String? copiedFrom,
    int? copies,
    int? errors,
  }) => FaceDesignerState(
    design: design ?? this.design,
    part: part ?? this.part,
    slot: slot == null ? this.slot : slot(),
    preset: preset == null ? this.preset : preset(),
    history: history ?? this.history,
    copiedFrom: copiedFrom ?? this.copiedFrom,
    copies: copies ?? this.copies,
    errors: errors ?? this.errors,
  );

  @override
  List<Object?> get props => [
    design,
    part,
    slot,
    preset,
    history,
    copiedFrom,
    copies,
    errors,
  ];
}
