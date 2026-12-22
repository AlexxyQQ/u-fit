import 'package:flutter/material.dart';

class HeartRangeBar extends StatelessWidget {
  const HeartRangeBar({
    required this.low,
    required this.high,
    required this.average,
    required this.color,
    super.key,
  });

  static const double floor = 40;
  static const double ceiling = 180;

  final int low;
  final int high;
  final int average;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final track = scheme.surfaceContainerHigh;
    final marker = scheme.onSurface;
    double at(int bpm) =>
        ((bpm - floor) / (ceiling - floor)).clamp(0.0, 1.0).toDouble();
    return ExcludeSemantics(
      child: SizedBox(
        height: 14,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            return Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  top: 3,
                  bottom: 3,
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      color: track,
                      shape: const StadiumBorder(),
                    ),
                  ),
                ),
                Positioned(
                  top: 3,
                  bottom: 3,
                  left: at(low) * width,
                  width: (at(high) - at(low)) * width,
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      color: color.withValues(alpha: 0.6),
                      shape: const StadiumBorder(),
                    ),
                  ),
                ),
                Positioned(
                  top: 0,
                  bottom: 0,
                  left: at(average) * width - 2,
                  width: 4,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: marker,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
