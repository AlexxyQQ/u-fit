import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../config/constants/gen/locale_keys.g.dart';
import '../../services/feedback/domain/enums/feedback_cue.dart';
import '../design/app_motion.dart';
import '../design/enums/status_tone.dart';
import '../feedback/feedback_scope.dart';
import '../widgets/toast_body.dart';
import 'app_popup_dialog.dart';

abstract final class ModalService {
  static const Duration toastStay = Duration(milliseconds: 2100);
  static const Duration toastStayLong = Duration(seconds: 4);

  static void showToast({
    required BuildContext context,
    required String message,
    StatusTone tone = StatusTone.info,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final reduced = AppMotion.reduced(context);
    final error = tone == StatusTone.error;
    if (error) {
      FeedbackScope.cue(context, cue: FeedbackCue.thock, sound: false);
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          key: const Key('app_toast'),
          content: Semantics(
            identifier: 'app_toast',
            liveRegion: true,
            child: ToastBody(tone: tone, message: message),
          ),
          action: actionLabel == null
              ? null
              : SnackBarAction(
                  key: const Key('app_toast_action'),
                  label: actionLabel,
                  onPressed: onAction ?? () {},
                ),
          duration: error || actionLabel != null ? toastStayLong : toastStay,
          shape: error
              ? StadiumBorder(
                  side: BorderSide(
                    color: Theme.of(
                      context,
                    ).colorScheme.error.withValues(alpha: 0.6),
                  ),
                )
              : null,
        ),
        snackBarAnimationStyle: AnimationStyle(
          duration: reduced ? Duration.zero : AppMotion.arc,
          reverseDuration: reduced ? Duration.zero : AppMotion.fast,
        ),
      );
  }

  static Future<T?> showSheet<T>({
    required BuildContext context,
    required WidgetBuilder builder,
    bool isDismissible = true,
    bool isScrollControlled = true,
    bool showDragHandle = true,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      useRootNavigator: true,
      useSafeArea: true,
      isDismissible: isDismissible,
      enableDrag: isDismissible,
      isScrollControlled: isScrollControlled,
      showDragHandle: isDismissible && showDragHandle,
      sheetAnimationStyle: AnimationStyle(
        duration: AppMotion.reduced(context) ? Duration.zero : AppMotion.sheet,
        reverseDuration: AppMotion.reduced(context)
            ? Duration.zero
            : AppMotion.fast,
        curve: AppMotion.smooth,
      ),
      builder: builder,
    );
  }

  static Future<T?> showPopup<T>({
    required BuildContext context,
    required WidgetBuilder builder,
    bool barrierDismissible = true,
  }) {
    return showDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: builder,
    );
  }

  static Future<bool> confirm({
    required BuildContext context,
    required String identifier,
    required String title,
    required String message,
    required String confirmLabel,
  }) async {
    final confirmed = await showPopup<bool>(
      context: context,
      builder: (dialogContext) => AppPopupDialog(
        title: title,
        content: Text(message),
        actions: [
          TextButton(
            key: Key('${identifier}_cancel'),
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(LocaleKeys.common_words_cancel.tr()),
          ),
          Semantics(
            identifier: '${identifier}_confirm',
            child: FilledButton(
              key: Key('${identifier}_confirm'),
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(dialogContext).colorScheme.error,
                foregroundColor: Theme.of(dialogContext).colorScheme.onError,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(confirmLabel),
            ),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }
}
