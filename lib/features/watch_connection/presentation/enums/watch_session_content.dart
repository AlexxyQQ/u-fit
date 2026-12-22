import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../core/services/watch_link/domain/enums/watch_session_error.dart';
import '../../../../core/services/watch_link/domain/enums/watch_session_phase.dart';

extension WatchSessionPhaseContent on WatchSessionPhase {
  IconData get icon => switch (this) {
    WatchSessionPhase.disconnected => Icons.bluetooth_disabled,
    WatchSessionPhase.connecting => Icons.bluetooth_searching,
    WatchSessionPhase.handshaking => Icons.sync,
    WatchSessionPhase.awaitingConfirmation => Icons.touch_app_outlined,
    WatchSessionPhase.ready => Icons.check_circle_outline,
    WatchSessionPhase.failed => Icons.error_outline,
  };

  String get title => switch (this) {
    WatchSessionPhase.disconnected =>
      LocaleKeys.features_watchConnection_status_disconnected.tr(),
    WatchSessionPhase.connecting =>
      LocaleKeys.features_watchConnection_status_connecting.tr(),
    WatchSessionPhase.handshaking =>
      LocaleKeys.features_watchConnection_status_handshaking.tr(),
    WatchSessionPhase.awaitingConfirmation =>
      LocaleKeys.features_watchConnection_status_awaitingConfirmation.tr(),
    WatchSessionPhase.ready =>
      LocaleKeys.features_watchConnection_status_ready.tr(),
    WatchSessionPhase.failed =>
      LocaleKeys.features_watchConnection_status_failed.tr(),
  };
}

extension WatchSessionErrorContent on WatchSessionError {
  String get message => switch (this) {
    WatchSessionError.noProtocolReply =>
      LocaleKeys.features_watchConnection_reasons_noProtocolReply.tr(),
    WatchSessionError.unsupportedProtocol =>
      LocaleKeys.features_watchConnection_reasons_unsupportedProtocol.tr(),
    WatchSessionError.bindRejected =>
      LocaleKeys.features_watchConnection_reasons_bindRejected.tr(),
    WatchSessionError.bindTimeout =>
      LocaleKeys.features_watchConnection_reasons_bindTimeout.tr(),
    WatchSessionError.firmwareUpdateMode =>
      LocaleKeys.features_watchConnection_reasons_firmwareUpdateMode.tr(),
    WatchSessionError.linkError =>
      LocaleKeys.features_watchConnection_reasons_linkError.tr(),
  };
}
