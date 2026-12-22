import 'package:flutter/material.dart';

import 'spark_splash.dart';

class SparkSplashFactory extends InteractiveInkFeatureFactory {
  const SparkSplashFactory();

  @override
  InteractiveInkFeature create({
    required MaterialInkController controller,
    required RenderBox referenceBox,
    required Offset position,
    required Color color,
    required TextDirection textDirection,
    bool containedInkWell = false,
    RectCallback? rectCallback,
    BorderRadius? borderRadius,
    ShapeBorder? customBorder,
    double? radius,
    VoidCallback? onRemoved,
  }) {
    final features =
        WidgetsBinding.instance.platformDispatcher.accessibilityFeatures;
    return SparkSplash(
      controller: controller,
      referenceBox: referenceBox,
      position: position,
      color: color,
      reduced: features.disableAnimations || features.reduceMotion,
      onRemoved: onRemoved,
    );
  }
}
