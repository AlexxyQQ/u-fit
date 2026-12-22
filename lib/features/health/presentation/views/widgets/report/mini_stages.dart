import 'package:flutter/material.dart';

import '../../../../../../core/presentation/presentation_exports.dart';

class MiniStages extends StatelessWidget {
  const MiniStages({
    required this.stages,
    this.height = 10,
    this.radius,
    super.key,
  });

  static const Duration delay = Duration(milliseconds: 300);
  static const Duration draw = Duration(milliseconds: 800);

  final List<(String, int, Color)> stages;
  final double height;
  final double? radius;

  @override
  Widget build(BuildContext context) {
    final reduced = AppMotion.reduced(context);
    final total = delay + draw;
    return Semantics(
      label: [for (final (label, _, _) in stages) label].join(', '),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius ?? height / 2),
        child: SizedBox(
          height: height,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: reduced ? 1 : 0, end: 1),
            duration: reduced ? Duration.zero : total,
            curve: Interval(
              delay.inMilliseconds / total.inMilliseconds,
              1,
              curve: const StepCurve(steps: 10),
            ),
            builder: (context, progress, _) => Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (_, minutes, color) in stages)
                  if (minutes > 0)
                    Expanded(
                      flex: minutes,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: FractionallySizedBox(
                          widthFactor: progress,
                          heightFactor: 1,
                          child: ColoredBox(color: color),
                        ),
                      ),
                    ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
