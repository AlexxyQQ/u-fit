import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/services/watch_link/domain/enums/watch_option.dart';
import '../../../../../../watch_settings/presentation/bloc/watch_controls_bloc.dart';
import '../widgets_exports.dart';

/// A switch row backed by one [WatchOption]; off until the watch has answered.
class OptionSwitchRow extends StatelessWidget {
  const OptionSwitchRow({
    required this.identifier,
    required this.title,
    required this.option,
    this.detail,
    this.isOn = _firstIsOn,
    this.valuesFor = _withFirst,
    super.key,
  });

  final String identifier;
  final String title;
  final WatchOption option;
  final String? detail;
  final bool Function(List<int> values) isOn;

  /// The numbers to send when the switch is flipped to `on`.
  final List<int> Function(List<int> current, bool on) valuesFor;

  static bool _firstIsOn(List<int> values) => values.first != 0;

  static List<int> _withFirst(List<int> current, bool on) => [
    on ? 1 : 0,
    ...current.skip(1),
  ];

  @override
  Widget build(BuildContext context) {
    final state = context.watch<WatchControlsBloc>().state;
    final values = state.options[option];
    return SettingsSwitchRow(
      identifier: identifier,
      title: title,
      detail: detail,
      value: values != null && values.isNotEmpty && isOn(values),
      onChanged: state.canAct && values != null && values.isNotEmpty
          ? (on) => context.read<WatchControlsBloc>().add(
              WatchControlsOptionChanged(
                option: option,
                values: valuesFor(values, on),
              ),
            )
          : null,
    );
  }
}
