import 'package:flutter/material.dart';

import '../design/app_radius.dart';
import '../motion/pusher.dart';

class RaisedButton extends StatelessWidget {
  const RaisedButton({
    required this.identifier,
    required this.label,
    required this.onPressed,
    super.key,
  });

  final String identifier;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final fill = Theme.of(context).colorScheme.primaryContainer;
    return Semantics(
      identifier: identifier,
      child: Pusher(
        enabled: onPressed != null,
        child: Stack(
          children: [
            if (onPressed != null)
              Positioned.fill(
                top: 1,
                bottom: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    boxShadow: [
                      BoxShadow(
                        color: Color.lerp(fill, Colors.black, 0.3)!,
                        offset: const Offset(0, 4),
                      ),
                      BoxShadow(
                        color: fill.withValues(alpha: 0.3),
                        offset: const Offset(0, 14),
                        blurRadius: 28,
                      ),
                    ],
                  ),
                ),
              ),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                key: Key(identifier),
                onPressed: onPressed,
                child: Text(label, textAlign: TextAlign.center),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
