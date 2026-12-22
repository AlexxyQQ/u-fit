import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../home/presentation/views/widgets/settings/widgets_exports.dart';
import '../../../../domain/entities/face_template.dart';
import '../../../../domain/enums/face_template_category.dart';
import '../../../bloc/watch_faces_bloc.dart';
import '../../../templates/face_templates.dart';
import 'face_gallery_tile.dart';

/// Ready-made faces: pick a category, then apply one in a tap or edit it.
class FaceGallerySection extends StatefulWidget {
  const FaceGallerySection({
    required this.state,
    required this.onEdit,
    this.templates = FaceTemplates.all,
    super.key,
  });

  final WatchFacesState state;
  final ValueChanged<FaceTemplate> onEdit;
  final List<FaceTemplate> templates;

  @override
  State<FaceGallerySection> createState() => _FaceGallerySectionState();
}

class _FaceGallerySectionState extends State<FaceGallerySection> {
  static const double _gap = 16;

  FaceTemplateCategory? _picked;

  String _title(FaceTemplateCategory category) => switch (category) {
    FaceTemplateCategory.analog =>
      LocaleKeys.features_watchFaces_gallery_analog.tr(),
    FaceTemplateCategory.digital =>
      LocaleKeys.features_watchFaces_gallery_digital.tr(),
    FaceTemplateCategory.unique =>
      LocaleKeys.features_watchFaces_gallery_unique.tr(),
  };

  @override
  Widget build(BuildContext context) {
    final categories = [
      for (final category in FaceTemplateCategory.values)
        if (widget.templates.any((template) => template.category == category))
          category,
    ];
    if (categories.isEmpty) {
      return const SizedBox.shrink();
    }
    final selected = categories.contains(_picked) ? _picked! : categories.first;
    final shown = [
      for (final template in widget.templates)
        if (template.category == selected) template,
    ];
    final state = widget.state;
    final canApply = state.canAct && state.supportsCustomFace;
    final theme = Theme.of(context);
    final accent = theme.colorScheme.primary;
    return KeyedSubtree(
      key: const Key('face_gallery'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              LocaleKeys.features_watchFaces_gallery_title.tr(),
              style: theme.textTheme.titleSmall?.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          SettingsFootNote(LocaleKeys.features_watchFaces_gallery_note.tr()),
          const SizedBox(height: 10),
          SettingsSegControl<FaceTemplateCategory>(
            identifier: 'face_gallery_category',
            options: [
              for (final category in categories)
                (value: category, label: _title(category)),
            ],
            selected: selected,
            onChanged: (value) => setState(() => _picked = value),
          ),
          const SizedBox(height: _gap),
          LayoutBuilder(
            builder: (context, box) {
              final width = (box.maxWidth - _gap) / 2;
              return Wrap(
                spacing: _gap,
                runSpacing: _gap,
                children: [
                  for (final template in shown)
                    SizedBox(
                      width: width,
                      child: FaceGalleryTile(
                        template: template,
                        canApply: canApply,
                        onEdit: () => widget.onEdit(template),
                        onApply: () => context.read<WatchFacesBloc>().add(
                          WatchFacesDesignSaved(
                            design: template.design.copyWith(
                              name:
                                  'features.watchFaces.templates.${template.id}'
                                      .tr(),
                            ),
                            accent: accent,
                            apply: true,
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
