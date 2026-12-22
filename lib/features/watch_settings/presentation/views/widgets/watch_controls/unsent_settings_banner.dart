import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';

class UnsentSettingsBanner extends StatelessWidget {
  const UnsentSettingsBanner({required this.onRetry, super.key});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    liveRegion: true,
    child: Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(LocaleKeys.features_watchControls_unsent.tr()),
            Semantics(
              identifier: 'watch_unsent_retry',
              child: TextButton(
                key: const Key('watch_unsent_retry'),
                onPressed: onRetry,
                child: Text(LocaleKeys.common_words_retry.tr()),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
