import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../bloc/watch_test_bloc.dart';

class TestStatusBanner extends StatelessWidget {
  const TestStatusBanner({required this.state, super.key});

  final WatchTestState state;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isReady = state.session.phase.isReady;
    final outcome = state.outcome;
    return Semantics(
      identifier: 'watch_test_status',
      liveRegion: true,
      child: Card(
        key: const Key('watch_test_status'),
        color: isReady ? colors.primaryContainer : colors.errorContainer,
        child: ListTile(
          leading: Icon(isReady ? Icons.check_circle_outline : Icons.link_off),
          title: Text(
            isReady
                ? LocaleKeys.features_watchTest_ready.tr()
                : LocaleKeys.features_watchTest_notReady.tr(),
          ),
          subtitle: outcome == null
              ? null
              : Text(
                  LocaleKeys.features_watchTest_lastResult.tr(
                    namedArgs: {'result': outcome.message},
                  ),
                ),
        ),
      ),
    );
  }
}
