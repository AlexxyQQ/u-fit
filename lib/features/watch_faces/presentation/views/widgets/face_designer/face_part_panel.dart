import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../home/presentation/views/widgets/settings/widgets_exports.dart';
import '../../../../domain/entities/face_design.dart';
import '../../../bloc/face_designer_cubit.dart';
import '../../../enums/face_part.dart';
import 'background_controls.dart';
import 'cap_controls.dart';
import 'disc_controls.dart';
import 'hand_controls.dart';
import 'marks_controls.dart';
import 'numbers_controls.dart';
import 'ring_controls.dart';
import 'slot_text_controls.dart';
import 'start_controls.dart';
import 'time_controls.dart';

class FacePartPanel extends StatelessWidget {
  const FacePartPanel({
    required this.state,
    this.scrollable = false,
    super.key,
  });

  final FaceDesignerState state;

  /// Fills the height it is given and scrolls inside the card, as the mockup does.
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<FaceDesignerCubit>();
    final part = state.part;
    final design = state.design;
    void change(String field, FaceDesign Function(FaceDesign current) next) =>
        cubit.edit(
          field: '${part.name}_$field',
          design: next(cubit.state.design),
        );
    final controls = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        switch (part) {
          FacePart.start => StartControls(state: state),
          FacePart.background => BackgroundControls(
            background: design.background,
          ),
          FacePart.hourHand => HandControls(
            hand: design.hourHand,
            onChanged: (field, value) =>
                change(field, (d) => d.copyWith(hourHand: value)),
          ),
          FacePart.minuteHand => HandControls(
            hand: design.minHand,
            onChanged: (field, value) =>
                change(field, (d) => d.copyWith(minHand: value)),
          ),
          FacePart.secondHand => HandControls(
            hand: design.secHand,
            onChanged: (field, value) =>
                change(field, (d) => d.copyWith(secHand: value)),
          ),
          FacePart.centre => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CapControls(size: design.capSize, colour: design.capColour),
              DiscControls(disc: design.disc),
            ],
          ),
          FacePart.hourMarks => MarksControls(
            marks: design.hourMarks,
            most: 60,
            onChanged: (field, value) =>
                change(field, (d) => d.copyWith(hourMarks: value)),
          ),
          FacePart.minuteMarks => MarksControls(
            marks: design.minuteMarks,
            most: 120,
            onChanged: (field, value) =>
                change(field, (d) => d.copyWith(minuteMarks: value)),
          ),
          FacePart.numbers => NumbersControls(numbers: design.numbers),
          FacePart.time => TimeControls(time: design.time),
          FacePart.top => SlotTextControls(
            slot: design.top,
            onChanged: (field, value) =>
                change(field, (d) => d.copyWith(top: value)),
          ),
          FacePart.bottom => SlotTextControls(
            slot: design.bottom,
            onChanged: (field, value) =>
                change(field, (d) => d.copyWith(bottom: value)),
          ),
          FacePart.left => SlotTextControls(
            slot: design.left,
            onChanged: (field, value) =>
                change(field, (d) => d.copyWith(left: value)),
          ),
          FacePart.right => SlotTextControls(
            slot: design.right,
            onChanged: (field, value) =>
                change(field, (d) => d.copyWith(right: value)),
          ),
          FacePart.ring1 => RingControls(
            ring: design.ring1,
            onChanged: (field, value) =>
                change(field, (d) => d.copyWith(ring1: value)),
          ),
          FacePart.ring2 => RingControls(
            ring: design.ring2,
            onChanged: (field, value) =>
                change(field, (d) => d.copyWith(ring2: value)),
          ),
        },
        if (part != FacePart.start)
          SettingsPillButton(
            identifier: 'face_part_reset',
            label: 'features.watchFaces.designer.reset'.tr(
              namedArgs: {'part': part.label},
            ),
            wide: true,
            onPressed: state.canReset ? cubit.reset : null,
          ),
      ],
    );
    // `.part-panel` padding 6 14 14.
    const padding = EdgeInsets.fromLTRB(14, 6, 14, 14);
    return scrollable
        ? SettingsCard(
            divided: false,
            padding: EdgeInsets.zero,
            children: [
              Expanded(
                // A new part starts at the top, like `panel.scrollTop = 0`.
                child: KeyedSubtree(
                  key: ValueKey(part),
                  child: SingleChildScrollView(
                    key: const Key('face_designer_panel'),
                    padding: padding,
                    child: controls,
                  ),
                ),
              ),
            ],
          )
        : SettingsCard(divided: false, padding: padding, children: [controls]);
  }
}
