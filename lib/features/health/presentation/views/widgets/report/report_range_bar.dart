import 'package:flutter/material.dart';

class ReportRangeBar extends StatelessWidget {
  const ReportRangeBar({
    required this.low,
    required this.high,
    required this.from,
    required this.to,
    required this.color,
    this.mid,
    super.key,
  });

  static const double height = 8;

  final num low;
  final num high;
  final num from;
  final num to;
  final Color color;
  final num? mid;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final mid = this.mid;
    return ExcludeSemantics(
      child: SizedBox(
        height: height,
        child: LayoutBuilder(
          builder: (context, constraints) {
            double at(num value) =>
                (value - from) / (to - from) * constraints.maxWidth;
            return Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      color: scheme.surfaceContainerHighest,
                      shape: const StadiumBorder(),
                    ),
                  ),
                ),
                Positioned(
                  top: 0,
                  bottom: 0,
                  left: at(low),
                  width: at(high) - at(low),
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      color: color.withValues(alpha: 0.6),
                      shape: const StadiumBorder(),
                    ),
                  ),
                ),
                if (mid != null)
                  Positioned(
                    top: -3,
                    left: at(mid) - 2,
                    width: 4,
                    height: 14,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: scheme.onSurface,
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
