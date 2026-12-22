import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../../services/feedback/domain/enums/feedback_cue.dart';
import '../design/app_motion.dart';
import '../feedback/feedback_scope.dart';
import 'tick_ring_painter.dart';

class TickRing extends StatefulWidget {
  const TickRing({
    required this.size,
    required this.searching,
    required this.complete,
    required this.child,
    super.key,
  });

  final double size;
  final bool searching;
  final bool complete;
  final Widget child;

  @override
  State<TickRing> createState() => _TickRingState();
}

class _TickRingState extends State<TickRing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );
  Timer? _ticking;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(TickRing oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
    if (widget.complete && !oldWidget.complete) {
      FeedbackScope.cue(context, cue: FeedbackCue.chime);
    }
  }

  @override
  void dispose() {
    _ticking?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _sync() {
    if (widget.searching && !AppMotion.reduced(context)) {
      if (!_controller.isAnimating) {
        _controller.repeat().ignore();
        _ticking = Timer.periodic(
          AppMotion.scanStep,
          (_) => FeedbackScope.cue(context, cue: FeedbackCue.click),
        );
      }
    } else {
      _ticking?.cancel();
      _ticking = null;
      _controller.reset();
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox.square(
      dimension: widget.size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: TweenAnimationBuilder<double>(
              key: ValueKey(widget.complete),
              tween: Tween(
                begin: widget.complete && !AppMotion.reduced(context) ? 0 : 1,
                end: 1,
              ),
              duration: AppMotion.slow,
              curve: AppMotion.detent,
              builder: (context, value, child) => Transform.rotate(
                angle: (1 - value) * -24 * pi / 180,
                child: Transform.scale(scale: 1.2 - 0.2 * value, child: child),
              ),
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) => CustomPaint(
                  painter: TickRingPainter(
                    lit: widget.complete
                        ? TickRingPainter.marks
                        : (_controller.value * TickRingPainter.marks).floor(),
                    color: widget.complete ? scheme.tertiary : scheme.primary,
                    track: scheme.onSurface.withValues(alpha: 0.18),
                    halo: (widget.complete ? scheme.tertiary : scheme.primary)
                        .withValues(alpha: 0.28),
                  ),
                ),
              ),
            ),
          ),
          widget.child,
        ],
      ),
    );
  }
}
