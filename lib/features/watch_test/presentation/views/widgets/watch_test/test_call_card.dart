import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../bloc/watch_test_bloc.dart';
import 'test_call_button.dart';

class TestCallCard extends StatefulWidget {
  const TestCallCard({required this.enabled, super.key});

  final bool enabled;

  @override
  State<TestCallCard> createState() => _TestCallCardState();
}

class _TestCallCardState extends State<TestCallCard> {
  final TextEditingController _name = TextEditingController(
    text: LocaleKeys.features_watchTest_defaults_callerName.tr(),
  );
  final TextEditingController _number = TextEditingController(
    text: LocaleKeys.features_watchTest_defaults_callerNumber.tr(),
  );

  @override
  void dispose() {
    _name.dispose();
    _number.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                LocaleKeys.features_watchTest_callTitle.tr(),
                style: theme.textTheme.titleMedium,
              ),
            ),
            Semantics(
              identifier: 'watch_test_caller_name_field',
              child: TextField(
                key: const Key('watch_test_caller_name_field'),
                controller: _name,
                decoration: InputDecoration(
                  labelText: LocaleKeys.features_watchTest_callerName.tr(),
                ),
              ),
            ),
            Semantics(
              identifier: 'watch_test_caller_number_field',
              child: TextField(
                key: const Key('watch_test_caller_number_field'),
                controller: _number,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: LocaleKeys.features_watchTest_callerNumber.tr(),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              spacing: AppSpacing.sm,
              children: [
                Expanded(
                  child: TestCallButton(
                    identifier: 'watch_test_incoming_call_button',
                    icon: Icons.call_outlined,
                    label: LocaleKeys.features_watchTest_incomingShort.tr(),
                    semanticLabel: LocaleKeys.features_watchTest_incomingCall
                        .tr(),
                    onPressed: widget.enabled
                        ? () => context.read<WatchTestBloc>().add(
                            WatchTestCallRequested(
                              name: _name.text,
                              number: _number.text,
                            ),
                          )
                        : null,
                  ),
                ),
                Expanded(
                  child: TestCallButton(
                    identifier: 'watch_test_end_call_button',
                    icon: Icons.call_end_outlined,
                    label: LocaleKeys.features_watchTest_endShort.tr(),
                    semanticLabel: LocaleKeys.features_watchTest_endCall.tr(),
                    onPressed: widget.enabled
                        ? () => context.read<WatchTestBloc>().add(
                            const WatchTestCallEndRequested(),
                          )
                        : null,
                  ),
                ),
                Expanded(
                  child: TestCallButton(
                    identifier: 'watch_test_missed_call_button',
                    icon: Icons.phone_missed_outlined,
                    label: LocaleKeys.features_watchTest_missedShort.tr(),
                    semanticLabel: LocaleKeys.features_watchTest_missedCall
                        .tr(),
                    onPressed: widget.enabled
                        ? () => context.read<WatchTestBloc>().add(
                            WatchTestMissedCallRequested(
                              name: _name.text,
                              number: _number.text,
                            ),
                          )
                        : null,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
