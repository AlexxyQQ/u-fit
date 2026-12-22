import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../domain/enums/test_app_kind.dart';
import '../../../bloc/watch_test_bloc.dart';
import '../../../enums/test_app_kind_content.dart';

class TestNotificationCard extends StatefulWidget {
  const TestNotificationCard({
    required this.app,
    required this.enabled,
    super.key,
  });

  final TestAppKind app;
  final bool enabled;

  @override
  State<TestNotificationCard> createState() => _TestNotificationCardState();
}

class _TestNotificationCardState extends State<TestNotificationCard> {
  final TextEditingController _title = TextEditingController(
    text: LocaleKeys.features_watchTest_defaults_title.tr(),
  );
  final TextEditingController _body = TextEditingController(
    text: LocaleKeys.features_watchTest_defaults_body.tr(),
  );

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  void _send() => context.read<WatchTestBloc>().add(
    WatchTestNotificationRequested(title: _title.text, body: _body.text),
  );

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
                LocaleKeys.features_watchTest_notificationTitle.tr(),
                style: theme.textTheme.titleMedium,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final app in TestAppKind.values)
                  Semantics(
                    identifier: 'watch_test_app_${app.name}',
                    child: ChoiceChip(
                      key: Key('watch_test_app_${app.name}'),
                      avatar: Icon(app.icon, size: 18),
                      label: Text(app.label),
                      selected: app == widget.app,
                      onSelected: (_) => context.read<WatchTestBloc>().add(
                        WatchTestAppChanged(app),
                      ),
                    ),
                  ),
              ],
            ),
            Semantics(
              identifier: 'watch_test_title_field',
              child: TextField(
                key: const Key('watch_test_title_field'),
                controller: _title,
                decoration: InputDecoration(
                  labelText: LocaleKeys.features_watchTest_titleField.tr(),
                ),
              ),
            ),
            Semantics(
              identifier: 'watch_test_body_field',
              child: TextField(
                key: const Key('watch_test_body_field'),
                controller: _body,
                decoration: InputDecoration(
                  labelText: LocaleKeys.features_watchTest_bodyField.tr(),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Semantics(
              identifier: 'watch_test_send_notification_button',
              container: true,
              button: true,
              enabled: widget.enabled,
              label: LocaleKeys.features_watchTest_sendNotification.tr(),
              onTap: widget.enabled ? _send : null,
              excludeSemantics: true,
              child: FilledButton.icon(
                key: const Key('watch_test_send_notification_button'),
                icon: const Icon(Icons.notifications_none_rounded),
                label: Text(LocaleKeys.features_watchTest_send.tr()),
                onPressed: widget.enabled ? _send : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
