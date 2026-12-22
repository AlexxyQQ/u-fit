import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../core/presentation/presentation_exports.dart';
import '../../../domain/entities/strava_auth_request.dart';

class StravaAuthSheet extends StatefulWidget {
  const StravaAuthSheet({required this.request, super.key});

  final StravaAuthRequest request;

  @override
  State<StravaAuthSheet> createState() => _StravaAuthSheetState();
}

class _StravaAuthSheetState extends State<StravaAuthSheet> {
  late final WebViewController _controller;
  bool _loading = true;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController();
    unawaited(_controller.setJavaScriptMode(JavaScriptMode.unrestricted));
    unawaited(
      _controller.setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) {
            if (mounted) {
              setState(() => _loading = true);
            }
          },
          onPageFinished: (_) {
            if (mounted) {
              setState(() => _loading = false);
            }
          },
          onNavigationRequest: _handleNavigation,
        ),
      ),
    );
    unawaited(_controller.loadRequest(Uri.parse(widget.request.authorizeUrl)));
  }

  NavigationDecision _handleNavigation(NavigationRequest request) {
    final uri = Uri.tryParse(request.url);
    final redirect = Uri.parse(widget.request.redirectUri);
    if (uri != null &&
        uri.scheme == redirect.scheme &&
        uri.host == redirect.host) {
      if (!_completed && mounted) {
        _completed = true;
        final code = uri.queryParameters['code'];
        Navigator.of(context).pop<String?>(code);
      }
      return NavigationDecision.prevent;
    }
    return NavigationDecision.navigate;
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height * 0.72;
    return AppBottomSheet(
      title: LocaleKeys.features_connectedApps_stravaAuth_title.tr(),
      actions: [
        TextButton(
          key: const Key('strava_auth_cancel'),
          onPressed: () => Navigator.of(context).pop(),
          child: Text(LocaleKeys.common_words_cancel.tr()),
        ),
      ],
      child: SizedBox(
        height: height,
        child: Stack(
          children: [
            WebViewWidget(controller: _controller),
            if (_loading)
              Align(
                alignment: Alignment.topCenter,
                child: LinearProgressIndicator(
                  semanticsLabel: LocaleKeys
                      .features_connectedApps_stravaAuth_loading
                      .tr(),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
