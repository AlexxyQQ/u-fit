import 'package:flutter/material.dart';

import '../../../../../../core/presentation/presentation_exports.dart';

class FaceTextControl extends StatefulWidget {
  const FaceTextControl({
    required this.identifier,
    required this.label,
    required this.value,
    required this.maxLength,
    required this.onChanged,
    super.key,
  });

  final String identifier;
  final String label;
  final String value;
  final int maxLength;
  final ValueChanged<String> onChanged;

  @override
  State<FaceTextControl> createState() => _FaceTextControlState();
}

class _FaceTextControlState extends State<FaceTextControl> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.value,
  );

  @override
  void didUpdateWidget(FaceTextControl oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != _controller.text) {
      _controller.text = widget.value;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.sm),
      borderSide: BorderSide(color: scheme.outlineVariant),
    );
    // `.text-field`: label over a 46 high recessed input, 6 apart.
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          Text(
            widget.label,
            style: theme.textTheme.titleSmall?.copyWith(fontSize: 13),
          ),
          Semantics(
            identifier: widget.identifier,
            label: widget.label,
            child: TextField(
              key: Key(widget.identifier),
              controller: _controller,
              maxLength: widget.maxLength,
              autocorrect: false,
              style: theme.textTheme.bodyMedium?.copyWith(fontSize: 14),
              decoration: InputDecoration(
                counterText: '',
                filled: true,
                fillColor: scheme.onSurface.withValues(alpha: 0.06),
                constraints: const BoxConstraints(minHeight: 46),
                contentPadding: const EdgeInsets.symmetric(horizontal: 10),
                enabledBorder: border,
                focusedBorder: border.copyWith(
                  borderSide: BorderSide(color: scheme.primary),
                ),
              ),
              onChanged: widget.onChanged,
            ),
          ),
        ],
      ),
    );
  }
}
