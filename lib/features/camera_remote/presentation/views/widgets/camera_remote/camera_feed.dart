import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import '../../../../../../core/presentation/presentation_exports.dart';

class CameraFeed extends StatelessWidget {
  const CameraFeed({
    required this.camera,
    required this.unavailable,
    required this.message,
    super.key,
  });

  static const double previewWidth = 100;

  final CameraController? camera;
  final bool unavailable;
  final String message;

  @override
  Widget build(BuildContext context) {
    final camera = this.camera;
    if (camera != null) {
      return FittedBox(
        fit: BoxFit.cover,
        clipBehavior: Clip.hardEdge,
        child: SizedBox(
          width: previewWidth,
          height: previewWidth * camera.value.aspectRatio,
          child: CameraPreview(camera),
        ),
      );
    }
    return Center(
      child: unavailable
          ? Padding(
              padding: const EdgeInsets.all(AppSpacing.hero),
              child: Text(
                message,
                key: const Key('camera_remote_unavailable'),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: TintColors.viewfinderMark,
                ),
              ),
            )
          : const CircularProgressIndicator(color: TintColors.viewfinderMark),
    );
  }
}
