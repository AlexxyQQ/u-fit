import 'package:flutter/material.dart';

import '../../../../../../core/presentation/presentation_exports.dart';

class SonarRings extends StatefulWidget {
  const SonarRings({required this.pings, super.key});

  static const double size = 210;
  static const int rings = 2;

  final int pings;

  @override
  State<SonarRings> createState() => _SonarRingsState();
}

class _SonarRingsState extends State<SonarRings>
    with SingleTickerProviderStateMixin {
  static final Duration _total =
      AppMotion.sonar + AppMotion.sonarLag * (SonarRings.rings - 1);

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _total,
  );

  @override
  void didUpdateWidget(SonarRings oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.pings != oldWidget.pings && !AppMotion.reduced(context)) {
      _controller.forward(from: 0).ignore();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => Stack(
          alignment: Alignment.center,
          children: [
            for (var ring = 0; ring < SonarRings.rings; ring++)
              _ring(context, ring),
          ],
        ),
      ),
    ),
  );

  Widget _ring(BuildContext context, int index) {
    final elapsed = _total * _controller.value - AppMotion.sonarLag * index;
    if (elapsed <= Duration.zero) {
      return const SizedBox.shrink();
    }
    final t = AppMotion.ping.transform(
      (elapsed.inMicroseconds / AppMotion.sonar.inMicroseconds).clamp(0, 1),
    );
    return Opacity(
      opacity: 0.9 * (1 - t),
      child: Transform.scale(
        scale: 0.95 + 0.67 * t,
        child: SizedBox.square(
          dimension: SonarRings.size,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Theme.of(context).colorScheme.tertiary,
                width: 2,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
