import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../core/presentation/presentation_exports.dart';

class CameraLink extends StatelessWidget {
  const CameraLink({required this.linked, required this.saved, super.key});

  static const double end = 56;
  static const double badge = 22;

  final bool linked;
  final bool saved;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final caption = theme.textTheme.labelSmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final dim = linked ? 1.0 : 0.5;
    return ExcludeSemantics(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: AppSpacing.md,
        children: [
          Opacity(
            opacity: dim,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: AppSpacing.xs,
              children: [
                Container(
                  width: end,
                  height: end,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: WatchColors.screen,
                    border: Border.all(color: WatchColors.rim, width: 5),
                  ),
                  child: const Icon(
                    Icons.radio_button_checked,
                    size: 30,
                    color: WatchColors.ink,
                  ),
                ),
                Text(
                  LocaleKeys.features_cameraRemote_watch.tr(),
                  style: caption,
                ),
              ],
            ),
          ),
          SizedBox(
            width: end,
            height: end,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Opacity(
                  opacity: dim,
                  child: DashedLine(color: scheme.onSurface, arrow: true),
                ),
                if (!linked)
                  const ToggleMark(
                    key: Key('camera_remote_link_off'),
                    on: false,
                    size: badge,
                  ),
              ],
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpacing.xs,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: end,
                    height: end,
                    decoration: BoxDecoration(
                      color: TintColors.viewfinder,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(
                        color: scheme.outlineVariant,
                        width: 2,
                      ),
                    ),
                    child: const Icon(
                      Icons.photo_outlined,
                      size: 28,
                      color: TintColors.viewfinderMark,
                    ),
                  ),
                  if (saved)
                    const Positioned(
                      top: -8,
                      right: -8,
                      child: ToggleMark(
                        key: Key('camera_remote_saved'),
                        on: true,
                        size: badge,
                      ),
                    ),
                ],
              ),
              Text(LocaleKeys.features_cameraRemote_photo.tr(), style: caption),
            ],
          ),
        ],
      ),
    );
  }
}
