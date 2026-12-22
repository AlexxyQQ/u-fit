import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../design/app_motion.dart';
import '../design/app_spacing.dart';
import '../design/enums/progress_fill_status.dart';

class ProgressFillButton extends StatefulWidget {
  const ProgressFillButton({
    required this.identifier,
    required this.label,
    required this.progress,
    required this.status,
    required this.onPressed,
    this.onCancel,
    this.cancelIdentifier,
    super.key,
  });

  final String identifier;
  final String label;
  final double progress;
  final ProgressFillStatus status;
  final VoidCallback? onPressed;
  final VoidCallback? onCancel;
  final String? cancelIdentifier;

  static const double minHeight = 48;
  static const int milestoneStep = 10;
  static const Duration doneHold = Duration(seconds: 2);

  @override
  State<ProgressFillButton> createState() => _ProgressFillButtonState();
}

class _ProgressFillButtonState extends State<ProgressFillButton> {
  late ProgressFillStatus _shown = widget.status.isBusy
      ? ProgressFillStatus.busy
      : ProgressFillStatus.idle;
  Timer? _hold;

  @override
  void didUpdateWidget(ProgressFillButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    final next = widget.status;
    if (next.isBusy ||
        oldWidget.status.isBusy ||
        next == ProgressFillStatus.idle) {
      _hold?.cancel();
      _shown = next;
      if (next == ProgressFillStatus.done) {
        _hold = Timer(ProgressFillButton.doneHold, () {
          if (mounted) {
            setState(() => _shown = ProgressFillStatus.idle);
          }
        });
      }
    }
  }

  @override
  void dispose() {
    _hold?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final busy = _shown.isBusy;
    final fraction = switch (_shown) {
      ProgressFillStatus.busy => widget.progress.clamp(0.0, 1.0),
      ProgressFillStatus.done => 1.0,
      _ => 0.0,
    };
    final percent = (fraction * 100).floor();
    final announced =
        percent ~/
        ProgressFillButton.milestoneStep *
        ProgressFillButton.milestoneStep;
    final enabled = widget.onPressed != null && !busy;
    final text = switch (_shown) {
      ProgressFillStatus.idle => widget.label,
      ProgressFillStatus.busy => _shown.labelKey.tr(
        namedArgs: {'percent': '$percent'},
      ),
      _ => _shown.labelKey.tr(),
    };
    final style = Theme.of(context).textTheme.labelLarge;
    final track = enabled || busy || _shown != ProgressFillStatus.idle
        ? scheme.secondaryContainer
        : scheme.onSurface.withValues(alpha: 0.12);
    final onTrack = enabled || busy || _shown != ProgressFillStatus.idle
        ? scheme.onSecondaryContainer
        : scheme.onSurface.withValues(alpha: 0.38);
    final duration = AppMotion.reduced(context)
        ? Duration.zero
        : AppMotion.fast;
    final button = Semantics(
      identifier: widget.identifier,
      container: true,
      button: true,
      enabled: enabled,
      liveRegion: true,
      label: widget.label,
      value: busy
          ? 'common.words.applying'.tr(namedArgs: {'percent': '$announced'})
          : _shown == ProgressFillStatus.idle
          ? null
          : _shown.labelKey.tr(),
      excludeSemantics: true,
      onTap: enabled ? widget.onPressed : null,
      child: Material(
        key: Key(widget.identifier),
        color: track,
        clipBehavior: Clip.antiAlias,
        shape: const StadiumBorder(),
        child: InkWell(
          onTap: enabled ? widget.onPressed : null,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: ProgressFillButton.minHeight,
            ),
            child: LayoutBuilder(
              builder: (context, box) {
                final label = Text(
                  text,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                );
                return Stack(
                  alignment: Alignment.center,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                      ),
                      child: DefaultTextStyle.merge(
                        style: style?.copyWith(color: onTrack),
                        child: label,
                      ),
                    ),
                    Positioned.fill(
                      child: TweenAnimationBuilder<double>(
                        tween: Tween<double>(end: fraction),
                        duration: duration,
                        builder: (context, value, _) => ClipRect(
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            widthFactor: value,
                            child: SizedBox(
                              width: box.maxWidth,
                              height: double.infinity,
                              child: ColoredBox(
                                color: scheme.primary,
                                child: Center(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSpacing.lg,
                                    ),
                                    child: DefaultTextStyle.merge(
                                      style: style?.copyWith(
                                        color: scheme.onPrimary,
                                      ),
                                      child: label,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        button,
        if (busy && widget.onCancel != null)
          Semantics(
            identifier: widget.cancelIdentifier,
            child: TextButton(
              key: widget.cancelIdentifier == null
                  ? null
                  : Key(widget.cancelIdentifier!),
              onPressed: widget.onCancel,
              child: Text('common.words.cancel'.tr()),
            ),
          ),
      ],
    );
  }
}
