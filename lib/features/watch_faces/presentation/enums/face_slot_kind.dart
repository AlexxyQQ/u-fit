import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../config/constants/gen/assets.gen.dart';
import '../../../../config/constants/gen/locale_keys.g.dart';

enum FaceSlotKind {
  builtIn(icon: Icons.watch_outlined),
  photo(icon: Icons.photo_outlined),
  design(icon: Icons.brush_outlined);

  const FaceSlotKind({required this.icon});

  factory FaceSlotKind.of({required int slot}) => switch (slot) {
    5 => photo,
    7 => design,
    _ => builtIn,
  };

  final IconData icon;

  static String? artwork({required int slot}) => switch (slot) {
    1 => Assets.images.faceBuiltin1.path,
    2 => Assets.images.faceBuiltin2.path,
    3 => Assets.images.faceBuiltin3.path,
    4 => Assets.images.faceBuiltin4.path,
    6 => Assets.images.faceBuiltin6.path,
    _ => null,
  };

  String label({required bool current}) {
    final name = switch (this) {
      builtIn => LocaleKeys.features_watchFaces_faces_builtIn,
      photo => LocaleKeys.features_watchFaces_faces_photoSlot,
      design => LocaleKeys.features_watchFaces_faces_designSlot,
    }.tr();
    return current ? '✓ $name' : name;
  }

  String artworkLabel({required int slot}) => switch (this) {
    builtIn => LocaleKeys.features_watchFaces_faces_builtInArt.tr(
      namedArgs: {'slot': '$slot'},
    ),
    photo => LocaleKeys.features_watchFaces_faces_photoSlot.tr(),
    design => LocaleKeys.features_watchFaces_faces_designSlot.tr(),
  };
}
