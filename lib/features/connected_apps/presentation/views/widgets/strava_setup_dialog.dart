import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../core/presentation/presentation_exports.dart';

typedef StravaSetupResult = ({String clientId, String clientSecret});

class StravaSetupDialog extends StatefulWidget {
  const StravaSetupDialog({super.key});

  @override
  State<StravaSetupDialog> createState() => _StravaSetupDialogState();
}

class _StravaSetupDialogState extends State<StravaSetupDialog> {
  final TextEditingController _clientIdController = TextEditingController();
  final TextEditingController _clientSecretController = TextEditingController();

  bool get _canSubmit =>
      _clientIdController.text.trim().isNotEmpty &&
      _clientSecretController.text.trim().isNotEmpty;

  @override
  void dispose() {
    _clientIdController.dispose();
    _clientSecretController.dispose();
    super.dispose();
  }

  void _onChanged(String _) => setState(() {});

  void _submit() {
    if (!_canSubmit) {
      return;
    }
    Navigator.of(context).pop<StravaSetupResult>((
      clientId: _clientIdController.text.trim(),
      clientSecret: _clientSecretController.text.trim(),
    ));
  }

  @override
  Widget build(BuildContext context) => AppPopupDialog(
    title: LocaleKeys.features_connectedApps_stravaSetup_title.tr(),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        Text(LocaleKeys.features_connectedApps_stravaSetup_body.tr()),
        Semantics(
          identifier: 'strava_setup_client_id',
          textField: true,
          child: TextField(
            key: const Key('strava_setup_client_id'),
            controller: _clientIdController,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.next,
            onChanged: _onChanged,
            decoration: InputDecoration(
              labelText: LocaleKeys.features_connectedApps_stravaSetup_clientId
                  .tr(),
            ),
          ),
        ),
        Semantics(
          identifier: 'strava_setup_client_secret',
          textField: true,
          child: TextField(
            key: const Key('strava_setup_client_secret'),
            controller: _clientSecretController,
            obscureText: true,
            textInputAction: TextInputAction.done,
            onChanged: _onChanged,
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              labelText: LocaleKeys
                  .features_connectedApps_stravaSetup_clientSecret
                  .tr(),
            ),
          ),
        ),
      ],
    ),
    actions: [
      TextButton(
        key: const Key('strava_setup_cancel'),
        onPressed: () => Navigator.of(context).pop(),
        child: Text(LocaleKeys.common_words_cancel.tr()),
      ),
      FilledButton(
        key: const Key('strava_setup_continue'),
        onPressed: _canSubmit ? _submit : null,
        child: Text(
          LocaleKeys.features_connectedApps_stravaSetup_continueButton.tr(),
        ),
      ),
    ],
  );
}
