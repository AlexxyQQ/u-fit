import 'package:flutter/widgets.dart';

import '../design/app_motion.dart';
import 'sector_clipper.dart';

class SweepReveal extends StatefulWidget {
  const SweepReveal({required this.child, super.key});

  final Widget child;

  @override
  State<SweepReveal> createState() => _SweepRevealState();
}

class _SweepRevealState extends State<SweepReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.sweep,
    value: 1,
  );
  Widget? _previous;

  @override
  void didUpdateWidget(SweepReveal oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.child.key == widget.child.key) {
      return;
    }
    _previous = oldWidget.child;
    if (AppMotion.reduced(context)) {
      _controller.value = 1;
    } else {
      _controller.forward(from: 0).ignore();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    builder: (context, _) => Stack(
      fit: StackFit.passthrough,
      children: [
        if (_controller.value < 1) ?_previous,
        ClipPath(
          key: widget.child.key,
          clipper: SectorClipper(
            fraction: Curves.easeInOutCubic.transform(_controller.value),
          ),
          child: widget.child,
        ),
      ],
    ),
  );
}
