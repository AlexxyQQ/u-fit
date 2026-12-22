import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../core/presentation/presentation_exports.dart';
import '../../../../watch_connection/presentation/bloc/watch_connection_bloc.dart';
import '../../bloc/about_you_cubit.dart';
import '../widgets/widgets_exports.dart';

@RoutePage()
class AboutYouScreen extends StatelessWidget implements AutoRouteWrapper {
  const AboutYouScreen({super.key});

  static const double gap = 14;

  @override
  Widget wrappedRoute(BuildContext context) => BlocProvider<AboutYouCubit>(
    create: (_) {
      final cubit = context.read<GetIt>()<AboutYouCubit>();
      unawaited(
        cubit.load(sync: context.read<WatchConnectionBloc>().state.isReady),
      );
      return cubit;
    },
    child: this,
  );

  @override
  Widget build(BuildContext context) {
    Localizations.localeOf(context);
    final theme = Theme.of(context);
    return Scaffold(
      body: AppContent(
        child: BlocConsumer<AboutYouCubit, AboutYouState>(
          listenWhen: (previous, current) =>
              previous.failure != current.failure && current.profile != null,
          listener: (context, state) {
            final failure = state.failure;
            if (failure != null &&
                context.read<WatchConnectionBloc>().state.isReady) {
              ModalService.showToast(
                context: context,
                message: failure.displayText,
                tone: StatusTone.error,
              );
            }
          },
          builder: (context, state) {
            final failure = state.failure;
            return ListView(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.xl,
                MediaQuery.paddingOf(context).top + AppSpacing.lg,
                AppSpacing.xl,
                AppSpacing.xl,
              ),
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: gap,
                  children: [
                    BackLink(
                      identifier: 'about_back',
                      label: LocaleKeys.features_aboutYou_back.tr(),
                    ),
                    Semantics(
                      identifier: 'about_title',
                      header: true,
                      child: Text(
                        LocaleKeys.features_aboutYou_title.tr(),
                        key: const Key('about_title'),
                        style: theme.textTheme.headlineSmall?.copyWith(
                          letterSpacing: -0.7,
                          height: 1.15,
                        ),
                      ),
                    ),
                    if (state.profile != null) ...[
                      BmiCard(
                        heightCm: state.heightCm,
                        weightKg: state.weightKg,
                        age: state.age,
                      ),
                      AboutFields(state: state),
                      AboutStats(state: state),
                      if (state.rows.isNotEmpty)
                        AboutWeekCard(rows: state.rows),
                      AboutZonesCard(maxHeartRate: state.maxHeartRate),
                      Text(
                        LocaleKeys.features_aboutYou_footnote.tr(),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ] else if (failure != null)
                      StateView(
                        identifier: 'about_error',
                        tone: StatusTone.error,
                        title: LocaleKeys.features_aboutYou_loadFailed.tr(),
                        message: failure.displayText,
                        actionLabel: LocaleKeys.features_aboutYou_retry.tr(),
                        onAction: () => unawaited(
                          context.read<AboutYouCubit>().load(sync: false),
                        ),
                      )
                    else
                      Center(
                        child: CircularProgressIndicator(
                          semanticsLabel: LocaleKeys.features_aboutYou_title
                              .tr(),
                        ),
                      ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
