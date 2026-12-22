import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../../core/presentation/presentation_exports.dart';

/// One goal: label, typed value with unit, and a slider over the same range.
class GoalScrub extends StatefulWidget {
  const GoalScrub({
    required this.identifier,
    required this.label,
    required this.inputLabel,
    required this.unit,
    required this.value,
    required this.min,
    required this.max,
    required this.step,
    required this.onChanged,
    this.divider = true,
    super.key,
  });

  final String identifier;
  final String label;
  final String inputLabel;
  final String unit;
  final int value;
  final int min;
  final int max;
  final int step;

  /// `.scrub` hairline; the last one in a card has none.
  final bool divider;

  /// Null while the control is disabled.
  final ValueChanged<int>? onChanged;

  @override
  State<GoalScrub> createState() => _GoalScrubState();
}

class _GoalScrubState extends State<GoalScrub> {
  late final TextEditingController _text = TextEditingController(
    text: '${_clamped(widget.value)}',
  );
  late double _drag = _clamped(widget.value).toDouble();
  String? _hint;

  int _clamped(int v) => v.clamp(widget.min, widget.max);

  @override
  void didUpdateWidget(GoalScrub old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value) {
      _drag = _clamped(widget.value).toDouble();
      _text.text = '${_clamped(widget.value)}';
    }
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _commit(int v) {
    _text.text = '$v';
    setState(() => _drag = v.toDouble());
    widget.onChanged?.call(v);
  }

  // Say so while typing, then pull a stray number back inside on submit.
  void _typed(String raw) {
    final v = int.tryParse(raw);
    setState(
      () => _hint = v == null || v < widget.min || v > widget.max
          ? LocaleKeys.features_home_goalsSection_range.tr(
              namedArgs: {'min': '${widget.min}', 'max': '${widget.max}'},
            )
          : null,
    );
  }

  void _submit(String raw) {
    final v = int.tryParse(raw);
    setState(() => _hint = null);
    if (v == null) {
      _text.text = '${_clamped(widget.value)}';
      return;
    }
    _commit(_clamped(v));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final enabled = widget.onChanged != null;
    final pill = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.pill),
      borderSide: BorderSide(color: scheme.outlineVariant),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        border: widget.divider
            ? Border(bottom: BorderSide(color: scheme.outlineVariant))
            : null,
      ),
      child: Padding(
        padding: const EdgeInsets.only(top: 6, bottom: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              spacing: 8,
              children: [
                Expanded(
                  child: Text(
                    widget.label,
                    style: theme.textTheme.titleSmall?.copyWith(fontSize: 13),
                  ),
                ),
                SizedBox(
                  width: 76,
                  height: 36,
                  child: TextField(
                    key: Key('${widget.identifier}_input'),
                    controller: _text,
                    enabled: enabled,
                    textAlign: TextAlign.center,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                    decoration: InputDecoration(
                      isDense: true,
                      filled: true,
                      fillColor: scheme.onSurface.withValues(alpha: 0.06),
                      // The filled pill is only as tall as its padding, so give it 36.
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      border: pill,
                      enabledBorder: pill,
                      disabledBorder: pill,
                      focusedBorder: pill.copyWith(
                        borderSide: BorderSide(color: scheme.primary),
                      ),
                      semanticCounterText: widget.inputLabel,
                    ),
                    onChanged: _typed,
                    onSubmitted: _submit,
                  ),
                ),
                if (widget.unit.isNotEmpty)
                  Text(
                    widget.unit,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontSize: 11.5,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
            Semantics(
              identifier: '${widget.identifier}_slider',
              label: widget.inputLabel,
              // No overlay so the track lines up with the label and the card edge.
              child: SliderTheme(
                data: SliderTheme.of(
                  context,
                ).copyWith(overlayShape: SliderComponentShape.noOverlay),
                child: Slider(
                  key: Key('${widget.identifier}_slider'),
                  value: _drag.clamp(
                    widget.min.toDouble(),
                    widget.max.toDouble(),
                  ),
                  min: widget.min.toDouble(),
                  max: widget.max.toDouble(),
                  divisions: (widget.max - widget.min) ~/ widget.step,
                  onChanged: enabled ? (v) => setState(() => _drag = v) : null,
                  onChangeEnd: enabled ? (v) => _commit(v.round()) : null,
                ),
              ),
            ),
            if (_hint != null)
              Text(
                _hint!,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontSize: 11.5,
                  color: scheme.primary,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
