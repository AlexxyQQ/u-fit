import 'package:flutter/widgets.dart';

import '../design/app_motion.dart';

class Tactile extends StatefulWidget {
  const Tactile({required this.child, this.enabled = true, super.key});

  final Widget child;
  final bool enabled;

  @override
  State<Tactile> createState() => _TactileState();
}

class _TactileState extends State<Tactile> {
  bool _pressed = false;

  void _hold({required bool down}) {
    if (_pressed != down) {
      setState(() => _pressed = down);
    }
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (_) => _hold(down: widget.enabled),
    onPointerUp: (_) => _hold(down: false),
    onPointerCancel: (_) => _hold(down: false),
    child: AnimatedScale(
      scale: _pressed && !AppMotion.reduced(context) ? 0.95 : 1,
      duration: AppMotion.base,
      curve: AppMotion.detent,
      child: widget.child,
    ),
  );
}
