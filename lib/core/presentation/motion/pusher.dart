import 'package:flutter/widgets.dart';

import '../../services/feedback/domain/enums/feedback_cue.dart';
import '../design/app_motion.dart';
import '../feedback/feedback_scope.dart';

class Pusher extends StatefulWidget {
  const Pusher({required this.child, this.enabled = true, super.key});

  final Widget child;
  final bool enabled;

  @override
  State<Pusher> createState() => _PusherState();
}

class _PusherState extends State<Pusher> {
  bool _pressed = false;

  void _press(PointerDownEvent event) {
    if (!widget.enabled) {
      return;
    }
    FeedbackScope.cue(context, cue: FeedbackCue.thock);
    setState(() => _pressed = true);
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: _press,
    onPointerUp: (_) => setState(() => _pressed = false),
    onPointerCancel: (_) => setState(() => _pressed = false),
    child: AnimatedScale(
      scale: _pressed && !AppMotion.reduced(context) ? 0.97 : 1,
      duration: AppMotion.instant,
      child: AnimatedSlide(
        offset: Offset(0, _pressed && !AppMotion.reduced(context) ? 0.04 : 0),
        duration: AppMotion.instant,
        child: widget.child,
      ),
    ),
  );
}
