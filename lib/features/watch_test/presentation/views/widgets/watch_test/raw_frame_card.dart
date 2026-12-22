import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../bloc/watch_test_bloc.dart';

class RawFrameCard extends StatefulWidget {
  const RawFrameCard({required this.enabled, super.key});

  final bool enabled;

  @override
  State<RawFrameCard> createState() => _RawFrameCardState();
}

class _RawFrameCardState extends State<RawFrameCard> {
  final TextEditingController _hex = TextEditingController();

  @override
  void dispose() {
    _hex.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              identifier: 'watch_test_raw_field',
              child: TextField(
                key: const Key('watch_test_raw_field'),
                controller: _hex,
                autocorrect: false,
                decoration: InputDecoration(
                  labelText: LocaleKeys.features_watchTest_rawField.tr(),
                  helperText: LocaleKeys.features_watchTest_rawHelp.tr(),
                  helperMaxLines: 3,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Semantics(
              identifier: 'watch_test_raw_button',
              child: OutlinedButton.icon(
                key: const Key('watch_test_raw_button'),
                icon: const Icon(Icons.terminal),
                label: Text(LocaleKeys.features_watchTest_sendRaw.tr()),
                onPressed: widget.enabled
                    ? () => context.read<WatchTestBloc>().add(
                        WatchTestRawFrameRequested(_hex.text),
                      )
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
