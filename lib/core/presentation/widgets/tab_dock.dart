import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';

import '../../services/feedback/domain/enums/feedback_cue.dart';
import '../design/app_motion.dart';
import '../feedback/feedback_scope.dart';
import 'dock_glyph.dart';
import 'dock_glyph_painter.dart';

class TabDock extends StatefulWidget {
  const TabDock({
    required this.identifier,
    required this.label,
    required this.icons,
    required this.labels,
    required this.current,
    required this.onSelected,
    this.compact = false,
    super.key,
  }) : assert(icons.length == labels.length);

  static const double clearance = 108;

  final String identifier;
  final String label;
  final List<DockGlyph> icons;
  final List<String> labels;
  final int current;
  final ValueChanged<int> onSelected;
  final bool compact;

  @override
  State<TabDock> createState() => _TabDockState();
}

class _TabDockState extends State<TabDock> {
  static const double _saturation = 1.6;

  static const ColorFilter _saturate = ColorFilter.matrix([
    0.213 + 0.787 * _saturation,
    0.715 - 0.715 * _saturation,
    0.072 - 0.072 * _saturation,
    0,
    0,
    0.213 - 0.213 * _saturation,
    0.715 + 0.285 * _saturation,
    0.072 - 0.072 * _saturation,
    0,
    0,
    0.213 - 0.213 * _saturation,
    0.715 - 0.715 * _saturation,
    0.072 + 0.928 * _saturation,
    0,
    0,
    0,
    0,
    0,
    1,
    0,
  ]);

  static const double _pad = 6;
  static const double _gap = 4;
  static const Duration _lead = Duration(milliseconds: 240);
  static const Duration _trail = Duration(milliseconds: 570);
  static const Duration _fold = Duration(milliseconds: 360);

  bool _rightward = true;
  int? _pressed;

  @override
  void didUpdateWidget(TabDock oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.current != oldWidget.current) {
      _rightward = widget.current > oldWidget.current;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final reduced = AppMotion.reduced(context);
    final count = widget.labels.length;
    final compact = widget.compact;
    final fold = reduced ? Duration.zero : _fold;
    final lead = reduced ? Duration.zero : _lead;
    final trail = reduced ? Duration.zero : _trail;
    const trailCurve = Interval(50 / 570, 1, curve: AppMotion.detent);
    final dock = Semantics(
      container: true,
      explicitChildNodes: true,
      label: widget.label,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: scheme.shadow.withValues(alpha: 0.42),
              offset: const Offset(0, 18),
              blurRadius: 40,
            ),
            BoxShadow(
              color: scheme.shadow.withValues(alpha: 0.22),
              offset: const Offset(0, 2),
              blurRadius: 6,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: BackdropFilter(
            filter: ImageFilter.compose(
              outer: _saturate,
              inner: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                // --surface-glass-strong at 84%, --border-specular.
                color: (dark ? const Color(0xFF121216) : Colors.white)
                    .withValues(alpha: 0.94 * 0.84),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: Colors.white.withValues(alpha: dark ? 0.2 : 0.9),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(_pad),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final step =
                        (constraints.maxWidth - _gap * (count - 1)) / count +
                        _gap;
                    return Stack(
                      children: [
                        TweenAnimationBuilder<double>(
                          tween: Tween(end: widget.current.toDouble()),
                          duration: _rightward ? trail : lead,
                          curve: _rightward ? trailCurve : AppMotion.smooth,
                          builder: (context, left, _) =>
                              TweenAnimationBuilder<double>(
                                tween: Tween(end: widget.current.toDouble()),
                                duration: _rightward ? lead : trail,
                                curve: _rightward
                                    ? AppMotion.smooth
                                    : trailCurve,
                                builder: (context, right, _) => Positioned(
                                  top: 0,
                                  bottom: 0,
                                  left: left * step,
                                  right: (count - 1 - right) * step,
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: scheme.primary.withValues(
                                        alpha: 0.16,
                                      ),
                                      borderRadius: BorderRadius.circular(22),
                                      border: Border.all(
                                        color: scheme.primary.withValues(
                                          alpha: 0.32,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                        ),
                        Material(
                          type: MaterialType.transparency,
                          child: Row(
                            spacing: _gap,
                            children: [
                              for (var index = 0; index < count; index++)
                                Expanded(
                                  child: _item(
                                    context: context,
                                    index: index,
                                    compact: compact,
                                    fold: fold,
                                    reduced: reduced,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
    final inset = MediaQuery.viewPaddingOf(context).bottom;
    return AnimatedPadding(
      duration: fold,
      curve: AppMotion.detent,
      padding: EdgeInsets.fromLTRB(
        compact ? 58 : 14,
        0,
        compact ? 58 : 14,
        max(inset, compact ? 12 : 16),
      ),
      child: reduced
          ? dock
          : TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: AppMotion.arc + const Duration(milliseconds: 80),
              curve: const Interval(80 / 720, 1, curve: AppMotion.swing),
              builder: (context, value, child) => Opacity(
                opacity: value.clamp(0, 1),
                child: Transform.translate(
                  offset: Offset(0, (1 - value) * 30),
                  child: FractionalTranslation(
                    translation: Offset(0, 1 - value),
                    child: Transform.scale(
                      scale: 0.9 + 0.1 * value,
                      child: child,
                    ),
                  ),
                ),
              ),
              child: dock,
            ),
    );
  }

  Widget _item({
    required BuildContext context,
    required int index,
    required bool compact,
    required Duration fold,
    required bool reduced,
  }) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final active = index == widget.current;
    return MergeSemantics(
      child: Semantics(
        identifier: '${widget.identifier}_$index',
        button: true,
        selected: active,
        inMutuallyExclusiveGroup: true,
        child: AnimatedScale(
          scale: _pressed == index && !reduced ? 0.9 : 1,
          duration: AppMotion.instant,
          child: InkWell(
            key: Key('${widget.identifier}_$index'),
            borderRadius: BorderRadius.circular(22),
            onHighlightChanged: (on) =>
                setState(() => _pressed = on ? index : null),
            onTap: () {
              if (!active) {
                FeedbackScope.cue(context, cue: FeedbackCue.detent);
              }
              widget.onSelected(index);
            },
            child: AnimatedContainer(
              duration: fold,
              curve: AppMotion.detent,
              height: compact ? 38 : 48,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TweenAnimationBuilder<double>(
                    key: ValueKey(active),
                    tween: Tween(begin: active && !reduced ? 0 : 1, end: 1),
                    duration: AppMotion.slow,
                    curve: AppMotion.detent,
                    builder: (context, value, child) => Transform.rotate(
                      angle: (1 - value) * -50 * pi / 180,
                      child: Transform.scale(
                        scale: 0.6 + 0.4 * value,
                        child: child,
                      ),
                    ),
                    child: TweenAnimationBuilder<Color?>(
                      tween: ColorTween(
                        end: active ? scheme.primary : scheme.onSurfaceVariant,
                      ),
                      duration: reduced ? Duration.zero : AppMotion.strike,
                      builder: (context, color, _) => CustomPaint(
                        size: const Size.square(18),
                        painter: DockGlyphPainter(
                          glyph: widget.icons[index],
                          color: color!,
                        ),
                      ),
                    ),
                  ),
                  ClipRect(
                    child: AnimatedAlign(
                      duration: fold,
                      curve: AppMotion.smooth,
                      alignment: Alignment.topCenter,
                      heightFactor: compact ? 0 : 1,
                      child: AnimatedOpacity(
                        duration: reduced ? Duration.zero : AppMotion.fast,
                        opacity: compact ? 0 : 1,
                        alwaysIncludeSemantics: true,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 3),
                          child: Text(
                            widget.labels[index],
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontSize: 11,
                              height: 1.2,
                              fontWeight: FontWeight.w600,
                              fontVariations: const [
                                FontVariation('wght', 600),
                              ],
                              color: active
                                  ? scheme.onSurface
                                  : scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
