import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../bloc/face_designer_cubit.dart';
import '../../../enums/face_part.dart';
import 'face_part_chip.dart';

class FacePartStrip extends StatelessWidget {
  const FacePartStrip({required this.selected, super.key});

  final FacePart selected;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    key: const Key('face_part_strip'),
    scrollDirection: Axis.horizontal,
    // `.part-strip` padding 4, gap 6.
    padding: const EdgeInsets.all(4),
    child: Row(
      spacing: 6,
      children: [
        for (final part in FacePart.values)
          FacePartChip(
            part: part,
            selected: part == selected,
            onTap: () => context.read<FaceDesignerCubit>().selectPart(part),
          ),
      ],
    ),
  );
}
