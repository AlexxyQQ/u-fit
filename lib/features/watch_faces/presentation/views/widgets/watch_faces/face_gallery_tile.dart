import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../home/presentation/views/widgets/settings/widgets_exports.dart';
import '../../../../domain/entities/face_template.dart';
import 'face_design_preview.dart';

class FaceGalleryTile extends StatelessWidget {
  const FaceGalleryTile({
    required this.template,
    required this.canApply,
    required this.onApply,
    required this.onEdit,
    super.key,
  });

  final FaceTemplate template;
  final bool canApply;
  final VoidCallback onApply;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final id = template.id;
    final name = 'features.watchFaces.templates.$id'.tr();
    final scheme = theme.colorScheme;
    // `.dial-gallery-tile`: padding 14 10 inside a 1.5 border, radius 22, gap 10;
    // a DecoratedBox border does not take up room, so it is added to the padding.
    return DecoratedBox(
      key: Key('face_gallery_tile_$id'),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: scheme.outlineVariant, width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 11.5, vertical: 15.5),
        child: Column(
          spacing: 10,
          children: [
            Semantics(
              label: name,
              image: true,
              child: ExcludeSemantics(
                child: SizedBox.square(
                  dimension: 84,
                  child: FaceDesignPreview(
                    design: template.design,
                    accent: scheme.primary,
                  ),
                ),
              ),
            ),
            Text(
              name,
              style: theme.textTheme.labelSmall?.copyWith(
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                SettingsPillButton(
                  identifier: 'face_gallery_apply_$id',
                  label: LocaleKeys.features_watchFaces_gallery_apply.tr(),
                  onPressed: canApply ? onApply : null,
                ),
                SettingsPillButton(
                  identifier: 'face_gallery_edit_$id',
                  label: LocaleKeys.features_watchFaces_gallery_edit.tr(),
                  onPressed: onEdit,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
