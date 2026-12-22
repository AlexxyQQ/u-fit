import 'package:flutter/material.dart';

/// A control inside `.part-panel`: the mockup closes each one with a hairline.
class FaceControlRow extends StatelessWidget {
  const FaceControlRow({
    required this.child,
    this.padding = EdgeInsets.zero,
    super.key,
  });

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      border: Border(
        bottom: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
      ),
    ),
    child: Padding(padding: padding, child: child),
  );
}
