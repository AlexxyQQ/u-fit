import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../../../../app/router/app_router.gr.dart';
import '../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../core/presentation/presentation_exports.dart';
import '../../bloc/watch_test_bloc.dart';
import '../widgets/watch_test/widgets_exports.dart';

@RoutePage()
class WatchTestScreen extends StatelessWidget implements AutoRouteWrapper {
  const WatchTestScreen({super.key});

  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider<WatchTestBloc>(
      create: (_) =>
          context.read<GetIt>()<WatchTestBloc>()..add(const WatchTestStarted()),
      child: this,
    );
  }

  @override
  Widget build(BuildContext context) {
    Localizations.localeOf(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          LocaleKeys.features_watchTest_title.tr(),
          key: const Key('watch_test_title'),
        ),
        actions: [
          Semantics(
            identifier: 'watch_test_log_button',
            child: IconButton(
              key: const Key('watch_test_log_button'),
              tooltip: LocaleKeys.features_watchTest_openLog.tr(),
              icon: const Icon(Icons.receipt_long_outlined),
              onPressed: () =>
                  unawaited(context.router.push(const WatchLogRoute())),
            ),
          ),
        ],
      ),
      body: AppContent(
        child: BlocConsumer<WatchTestBloc, WatchTestState>(
          listenWhen: (previous, current) =>
              previous.outcomeCount != current.outcomeCount,
          listener: (context, state) => ModalService.showToast(
            context: context,
            message: state.outcome!.message,
            tone: state.outcome!.tone,
          ),
          builder: (context, state) => SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TestStatusBanner(state: state),
                const SizedBox(height: 12),
                TestNotificationCard(app: state.app, enabled: state.canSend),
                const SizedBox(height: 12),
                TestCallCard(enabled: state.canSend),
                const SizedBox(height: 12),
                RawFrameCard(enabled: state.canSend),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
