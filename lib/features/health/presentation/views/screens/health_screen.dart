import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../config/constants/paths/app_path.dart';
import '../../../../../core/presentation/presentation_exports.dart';
import '../../../../home/presentation/views/widgets/home/widgets_exports.dart';
import '../../../../watch_connection/presentation/bloc/watch_connection_bloc.dart';
import '../../bloc/health_report_cubit.dart';
import '../../enums/health_metric.dart';
import '../widgets/report/widgets_exports.dart';

@RoutePage()
class HealthScreen extends StatelessWidget implements AutoRouteWrapper {
  const HealthScreen({
    @PathParam(AppPaths.healthParam) required this.metric,
    super.key,
  });

  static const double gap = 14;

  final String metric;

  @override
  Widget wrappedRoute(BuildContext context) => BlocProvider<HealthReportCubit>(
    create: (_) {
      final cubit = context.read<GetIt>()<HealthReportCubit>(
        param1: HealthMetric.parse(metric),
      );
      if (context.read<WatchConnectionBloc>().state.isReady) {
        unawaited(cubit.sync());
      }
      return cubit;
    },
    child: this,
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppContent(
        child: BlocConsumer<HealthReportCubit, HealthReportState>(
          listenWhen: (previous, current) =>
              current.notice != null && previous.notice != current.notice,
          listener: (context, state) {
            final notice = state.notice;
            if (notice != null) {
              ModalService.showToast(
                context: context,
                message: notice.message(metric: state.report.title),
                tone: notice.tone,
              );
            }
          },
          builder: (context, state) {
            return ListView(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.xl,
                MediaQuery.paddingOf(context).top + AppSpacing.lg,
                AppSpacing.xl,
                AppSpacing.xl,
              ),
              children: [
                BackLink(
                  identifier: 'health_back',
                  label: LocaleKeys.features_health_back.tr(),
                ),
                const SizedBox(height: AppSpacing.lg),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: gap,
                  children: [
                    LayoutBuilder(
                      builder: (context, constraints) => Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: AppSpacing.sm,
                        children: [
                          Expanded(
                            child: PageHead(
                              identifier: 'health_title',
                              kicker: LocaleKeys.features_health_today.tr(),
                              title: state.report.title,
                            ),
                          ),
                          if (state.metric.estimate)
                            ConstrainedBox(
                              constraints: BoxConstraints(
                                maxWidth: constraints.maxWidth * 0.55,
                              ),
                              child: const ReportEstimateChip(),
                            ),
                        ],
                      ),
                    ),
                    ReportHero(state: state),
                    if (state.todayReadings.isNotEmpty)
                      ReportDayChart(state: state),
                    Card(
                      margin: EdgeInsets.zero,
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Semantics(
                              header: true,
                              child: Text(
                                LocaleKeys.features_health_lastWeek.tr(),
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                            ),
                            ReportChart(state: state),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.sm),
                      child: ReportSortChips(
                        selected: state.sort,
                        onSelected: (sort) =>
                            context.read<HealthReportCubit>().sort(sort: sort),
                      ),
                    ),
                    ReportRecords(state: state),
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
