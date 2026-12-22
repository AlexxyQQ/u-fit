import 'package:flutter/widgets.dart';

import '../design/app_motion.dart';

class Beat extends StatefulWidget {
  const Beat({required this.child, this.active = true, super.key});

  final Widget child;
  final bool active;

  @override
  State<Beat> createState() => _BeatState();
}

class _BeatState extends State<Beat> with SingleTickerProviderStateMixin {
  static final Animatable<double> _lubDub = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween<double>(
        begin: 1,
        end: 1.16,
      ).chain(CurveTween(curve: Curves.easeOut)),
      weight: 8,
    ),
    TweenSequenceItem(
      tween: Tween<double>(
        begin: 1.16,
        end: 1,
      ).chain(CurveTween(curve: Curves.easeOut)),
      weight: 8,
    ),
    TweenSequenceItem(
      tween: Tween<double>(
        begin: 1,
        end: 1.1,
      ).chain(CurveTween(curve: Curves.easeOut)),
      weight: 8,
    ),
    TweenSequenceItem(
      tween: Tween<double>(
        begin: 1.1,
        end: 1,
      ).chain(CurveTween(curve: Curves.easeOut)),
      weight: 12,
    ),
    TweenSequenceItem(tween: ConstantTween<double>(1), weight: 64),
  ]);

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.beat,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(Beat oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _sync() {
    if (widget.active && !AppMotion.reduced(context)) {
      if (!_controller.isAnimating) {
        _controller.repeat().ignore();
      }
    } else {
      _controller.reset();
    }
  }

  @override
  Widget build(BuildContext context) =>
      ScaleTransition(scale: _controller.drive(_lubDub), child: widget.child);
}
