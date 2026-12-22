import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../core/presentation/presentation_exports.dart';
import '../../bloc/watch_log_cubit.dart';
import '../widgets/watch_log/widgets_exports.dart';

@RoutePage()
class WatchLogScreen extends StatelessWidget implements AutoRouteWrapper {
  const WatchLogScreen({super.key});

  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider<WatchLogCubit>(
      create: (_) => context.read<GetIt>()<WatchLogCubit>(),
      child: this,
    );
  }

  @override
  Widget build(BuildContext context) {
    Localizations.localeOf(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          LocaleKeys.features_watchTest_logTitle.tr(),
          key: const Key('watch_log_title'),
        ),
        actions: [
          Semantics(
            identifier: 'watch_log_clear_button',
            child: IconButton(
              key: const Key('watch_log_clear_button'),
              tooltip: LocaleKeys.features_watchTest_clearLog.tr(),
              icon: const Icon(Icons.delete_outline),
              onPressed: () => context.read<WatchLogCubit>().clear(),
            ),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: AppContent(
          child: BlocBuilder<WatchLogCubit, WatchLogState>(
            builder: (context, state) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: state.entries.isEmpty
                      ? Center(
                          child: IconNote(
                            icon: Icons.schedule_rounded,
                            text: LocaleKeys.features_watchTest_logEmpty.tr(),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.md,
                          ),
                          itemCount: state.entries.length,
                          itemBuilder: (context, index) => WatchLogTile(
                            entry: state.entries[index],
                            last: index == state.entries.length - 1,
                          ),
                        ),
                ),
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Center(
                    child: IconNote(
                      icon: Icons.lock_outline_rounded,
                      text: LocaleKeys.features_watchTest_logBlocked.tr(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
