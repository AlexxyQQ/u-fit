import 'dart:math';

import 'package:flutter/material.dart';

import '../../../../../../core/presentation/design/app_motion.dart';

class ZoneMarker extends StatelessWidget {
  const ZoneMarker({
    required this.position,
    required this.size,
    required this.top,
    required this.ring,
    this.diamond = false,
    super.key,
  });

  static const int resolution = 1000;

  final double position;
  final double size;
  final double top;
  final double ring;
  final bool diamond;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final background = Theme.of(context).scaffoldBackgroundColor;
    return Positioned(
      top: top,
      left: 0,
      right: 0,
      height: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: position, end: position),
        duration: AppMotion.reduced(context) ? Duration.zero : AppMotion.base,
        curve: Curves.ease,
        builder: (context, value, child) {
          final before = (value.clamp(0.0, 1.0) * resolution).round();
          return Row(
            children: [
              Expanded(flex: before, child: const SizedBox.shrink()),
              SizedBox(
                width: 0,
                height: size,
                child: OverflowBox(
                  maxWidth: size,
                  maxHeight: size,
                  child: child,
                ),
              ),
              Expanded(
                flex: resolution - before,
                child: const SizedBox.shrink(),
              ),
            ],
          );
        },
        child: Transform.rotate(
          angle: diamond ? pi / 4 : 0,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: scheme.onSurface,
              borderRadius: BorderRadius.circular(diamond ? 2 : size),
              boxShadow: [BoxShadow(color: background, spreadRadius: ring)],
            ),
            child: SizedBox.square(dimension: size),
          ),
        ),
      ),
    );
  }
}
