import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../../../watch_faces/domain/entities/active_watch_face.dart';
import '../../../../../watch_faces/presentation/enums/face_slot_kind.dart';
import '../../../../../watch_faces/presentation/views/widgets/watch_faces/face_design_preview.dart';

class ActiveFaceDial extends StatelessWidget {
  const ActiveFaceDial({
    required this.face,
    required this.accent,
    required this.shift,
    super.key,
  });

  final ActiveWatchFace? face;
  final Color accent;
  final Duration shift;

  @override
  Widget build(BuildContext context) {
    final active = face;
    if (active == null) {
      return WatchDial(
        face: WatchFaceStyle.rotary,
        accent: accent,
        shift: shift,
      );
    }
    final design = active.saved?.design;
    if (design != null) {
      return FaceDesignPreview(design: design, accent: accent);
    }
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final kind = FaceSlotKind.of(slot: active.slot);
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: AppSpacing.sm,
        children: [
          Icon(kind.icon, size: 40, color: scheme.onSurfaceVariant),
          Text(
            '${active.slot}',
            key: const Key('dashboard_face_slot'),
            style: textTheme.headlineMedium?.copyWith(color: scheme.onSurface),
          ),
          Text(
            LocaleKeys.features_home_dashboard_face_genericArt.tr(),
            textAlign: TextAlign.center,
            style: textTheme.labelSmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
