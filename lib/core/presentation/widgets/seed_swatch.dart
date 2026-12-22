import 'package:flutter/material.dart';

import '../../services/feedback/domain/enums/feedback_cue.dart';
import '../feedback/feedback_scope.dart';
import '../motion/notch.dart';

class SeedSwatch extends StatelessWidget {
  const SeedSwatch({
    required this.identifier,
    required this.label,
    required this.selected,
    required this.onTap,
    this.color,
    this.diameter = 30,
    this.hit = const Size.square(48),
    super.key,
  });

  final String identifier;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? color;
  final double diameter;
  final Size hit;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fill = color;
    return MergeSemantics(
      child: Semantics(
        identifier: identifier,
        label: label,
        button: true,
        selected: selected,
        inMutuallyExclusiveGroup: true,
        child: InkResponse(
          key: Key(identifier),
          radius: 24,
          onTap: () {
            FeedbackScope.cue(context, cue: FeedbackCue.detent);
            onTap();
          },
          child: SizedBox.fromSize(
            size: hit,
            child: Center(
              child: Notch(
                active: selected,
                child: Container(
                  width: diameter,
                  height: diameter,
                  decoration: BoxDecoration(
                    color: fill,
                    gradient: fill == null
                        ? SweepGradient(
                            colors: [
                              for (var hue = 0; hue <= 360; hue += 60)
                                HSVColor.fromAHSV(
                                  1,
                                  hue % 360,
                                  0.75,
                                  0.95,
                                ).toColor(),
                            ],
                          )
                        : null,
                    shape: BoxShape.circle,
                    border: selected
                        ? Border.all(color: scheme.surface, width: 2)
                        : null,
                    boxShadow: selected
                        ? [BoxShadow(color: scheme.onSurface, spreadRadius: 2)]
                        : null,
                  ),
                  child: selected || fill == null
                      ? Icon(
                          selected ? Icons.check : Icons.add,
                          size: 16,
                          color: fill != null && fill.computeLuminance() < 0.18
                              ? Colors.white
                              : Colors.black,
                        )
                      : null,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
