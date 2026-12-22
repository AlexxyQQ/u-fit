import 'package:flutter/material.dart';

import '../design/enums/status_tone.dart';
import '../motion/draw_check.dart';
import '../motion/notch.dart';

class StatusMark extends StatelessWidget {
  const StatusMark({required this.tone, this.size = 22, super.key});

  final StatusTone tone;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ink = tone.ink(scheme);
    return ExcludeSemantics(
      child: Notch(
        active: true,
        child: SizedBox.square(
          dimension: size,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: tone == StatusTone.warning ? null : tone.fill(scheme),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: switch (tone) {
                StatusTone.info => Icon(
                  Icons.circle,
                  size: size * 0.32,
                  color: ink,
                ),
                StatusTone.success => DrawCheck(color: ink, size: size * 0.56),
                StatusTone.warning => Icon(
                  Icons.warning_rounded,
                  size: size,
                  color: tone.fill(scheme),
                ),
                StatusTone.error => Icon(
                  Icons.priority_high_rounded,
                  size: size * 0.62,
                  color: ink,
                ),
              },
            ),
          ),
        ),
      ),
    );
  }
}
