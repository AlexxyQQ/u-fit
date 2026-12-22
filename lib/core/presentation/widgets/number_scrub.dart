import 'dart:math';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../config/constants/gen/locale_keys.g.dart';
import '../../services/feedback/domain/enums/feedback_cue.dart';
import '../design/app_radius.dart';
import '../design/app_spacing.dart';
import '../feedback/feedback_scope.dart';
import 'ringed_thumb_shape.dart';

class NumberScrub extends StatefulWidget {
  const NumberScrub({
    required this.identifier,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    required this.majorTick,
    this.unit = '',
    this.step = 1,
    super.key,
  });

  final String identifier;
  final String label;
  final int value;
  final int min;
  final int max;
  final int step;
  final int majorTick;
  final String unit;
  final ValueChanged<int> onChanged;

  @override
  State<NumberScrub> createState() => _NumberScrubState();
}

class _NumberScrubState extends State<NumberScrub> {
  late final TextEditingController _controller = TextEditingController(
    text: '${widget.value}',
  );
  late final FocusNode _focus = FocusNode()..addListener(_onFocusChanged);
  bool _outOfRange = false;

  @override
  void didUpdateWidget(NumberScrub oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value && !_focus.hasFocus) {
      _controller.text = '${widget.value}';
    }
  }

  @override
  void dispose() {
    _focus.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onTyped(String text) {
    final typed = int.tryParse(text);
    final inside =
        typed != null &&
        typed >= widget.min &&
        typed <= widget.max &&
        typed % widget.step == 0;
    setState(() => _outOfRange = text.isNotEmpty && !inside);
    if (inside) {
      widget.onChanged(typed);
    }
  }

  void _onFocusChanged() {
    if (_focus.hasFocus) {
      return;
    }
    final typed = int.tryParse(_controller.text);
    final kept = typed == null
        ? widget.value
        : min(
            widget.max,
            max(widget.min, (typed / widget.step).round() * widget.step),
          );
    _controller.text = '$kept';
    setState(() => _outOfRange = false);
    if (kept != widget.value) {
      widget.onChanged(kept);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final pill = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.pill),
      borderSide: BorderSide(color: scheme.outlineVariant),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(widget.label, style: theme.textTheme.titleSmall),
            ),
            const SizedBox(width: AppSpacing.sm),
            SizedBox(
              width: min(MediaQuery.textScalerOf(context).scale(76), 112),
              child: Semantics(
                identifier: '${widget.identifier}_field',
                label: widget.label,
                child: TextField(
                  key: Key('${widget.identifier}_field'),
                  controller: _controller,
                  focusNode: _focus,
                  keyboardType: TextInputType.numberWithOptions(
                    signed: widget.min < 0,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                      RegExp(widget.min < 0 ? r'^-?\d*' : r'^\d*'),
                    ),
                  ],
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelLarge?.copyWith(fontSize: 15),
                  decoration: InputDecoration(
                    isDense: true,
                    filled: true,
                    fillColor: scheme.surfaceContainerHighest,
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.sm,
                    ),
                    enabledBorder: pill,
                    focusedBorder: pill.copyWith(
                      borderSide: BorderSide(color: scheme.primary),
                    ),
                  ),
                  onChanged: _onTyped,
                  onTapOutside: (_) => _focus.unfocus(),
                ),
              ),
            ),
            if (widget.unit.isNotEmpty) ...[
              const SizedBox(width: AppSpacing.sm),
              Text(
                widget.unit,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
        Semantics(
          identifier: '${widget.identifier}_slider',
          label: widget.label,
          child: Slider(
            key: Key('${widget.identifier}_slider'),
            padding: const EdgeInsets.symmetric(
              horizontal: RingedThumbShape.radius,
              vertical: AppSpacing.xs,
            ),
            value: min(widget.max, max(widget.min, widget.value)).toDouble(),
            min: widget.min.toDouble(),
            max: widget.max.toDouble(),
            divisions: (widget.max - widget.min) ~/ widget.step,
            onChanged: (value) {
              _focus.unfocus();
              final snapped = (value / widget.step).round() * widget.step;
              if (snapped != widget.value) {
                FeedbackScope.cue(context, cue: FeedbackCue.detent);
              }
              widget.onChanged(snapped);
            },
          ),
        ),
        ExcludeSemantics(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: RingedThumbShape.radius,
            ),
            child: SizedBox(
              height: 5,
              child: Stack(
                children: [
                  for (
                    var tick =
                        (widget.min / widget.majorTick).ceil() *
                        widget.majorTick;
                    tick <= widget.max;
                    tick += widget.majorTick
                  )
                    Align(
                      alignment: Alignment(
                        2 * (tick - widget.min) / (widget.max - widget.min) - 1,
                        0,
                      ),
                      child: SizedBox(
                        width: 1,
                        height: 5,
                        child: ColoredBox(color: scheme.outline),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        if (_outOfRange)
          Semantics(
            liveRegion: true,
            child: Text(
              LocaleKeys.common_enterRange.tr(
                namedArgs: {'min': '${widget.min}', 'max': '${widget.max}'},
              ),
              style: theme.textTheme.bodySmall?.copyWith(color: scheme.error),
            ),
          ),
      ],
    );
  }
}
