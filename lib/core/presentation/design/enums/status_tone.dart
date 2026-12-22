import 'package:flutter/material.dart';

import '../watch_colors.dart';

enum StatusTone {
  info,
  success,
  warning,
  error;

  Color fill(ColorScheme scheme) => switch (this) {
    info => scheme.primaryContainer,
    success => scheme.tertiary,
    warning => WatchColors.caution,
    error =>
      scheme.brightness == Brightness.dark
          ? scheme.errorContainer
          : scheme.error,
  };

  Color ink(ColorScheme scheme) => switch (this) {
    info => scheme.onPrimaryContainer,
    success => scheme.onTertiary,
    warning => WatchColors.screen,
    error =>
      scheme.brightness == Brightness.dark
          ? scheme.onErrorContainer
          : scheme.onError,
  };
}
