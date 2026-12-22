import 'dart:math';

import 'package:flutter/material.dart';

import '../design/watch_colors.dart';

class WatchPreview extends StatelessWidget {
  const WatchPreview({
    required this.size,
    required this.semanticLabel,
    required this.child,
    this.sheen,
    super.key,
  });

  final double size;
  final String semanticLabel;
  final Widget child;
  final double? sheen;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      image: true,
      label: semanticLabel,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: size,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: WatchColors.titanium,
            ),
            boxShadow: [
              BoxShadow(
                color: scheme.shadow.withValues(alpha: 0.55),
                blurRadius: size * 0.24,
                offset: Offset(0, size * 0.11),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.all(size * 0.05),
            child: ClipOval(
              child: ColoredBox(
                color: WatchColors.screen,
                child: DecoratedBox(
                  position: DecorationPosition.foreground,
                  decoration: BoxDecoration(
                    gradient: sheen == null
                        ? LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.center,
                            colors: [
                              Colors.white.withValues(alpha: 0.2),
                              Colors.white.withValues(alpha: 0),
                            ],
                          )
                        : _glint(sheen!),
                  ),
                  child: SizedBox.expand(child: child),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  static LinearGradient _glint(double degrees) {
    final radians = degrees * pi / 180;
    final heading = Alignment(sin(radians), -cos(radians));
    return LinearGradient(
      begin: -heading,
      end: heading,
      colors: [
        Colors.transparent,
        Colors.white.withValues(alpha: 0.32),
        const Color(0xFFA0D2FF).withValues(alpha: 0.16),
        Colors.transparent,
      ],
      stops: const [0.24, 0.48, 0.55, 0.76],
    );
  }
}
