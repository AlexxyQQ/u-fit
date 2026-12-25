import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../bloc/health_report_cubit.dart';
import '../../../reports/report_day.dart';
import 'report_dialogs.dart';
import 'report_record.dart';

class ReportRecords extends StatefulWidget {
  const ReportRecords({required this.state, super.key});

  final HealthReportState state;

  @override
  State<ReportRecords> createState() => _ReportRecordsState();
}

class _ReportRecordsState extends State<ReportRecords> {
  int? _open;

  Future<void> _edit(ReportDay record) async {
    final cubit = context.read<HealthReportCubit>();
    final values = await ReportDialogs.edit(
      context: context,
      state: widget.state,
      record: record,
    );
    if (values != null) {
      await cubit.edit(date: record.date, values: values);
    }
  }

  Future<void> _deleteMetric(ReportDay record) async {
    final cubit = context.read<HealthReportCubit>();
    final confirmed = await ReportDialogs.confirmMetric(
      context: context,
      state: widget.state,
      record: record,
    );
    if (confirmed) {
      await cubit.deleteMetric(date: record.date);
    }
  }

  Future<void> _deleteDay(ReportDay record) async {
    final cubit = context.read<HealthReportCubit>();
    final confirmed = await ReportDialogs.confirmDay(
      context: context,
      record: record,
    );
    if (confirmed) {
      await cubit.deleteDay(date: record.date);
    }
  }

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, record) in widget.state.records.indexed) ...[
            if (index > 0)
              Divider(
                height: 1,
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
            ReportRecord(
              state: widget.state,
              record: record,
              open: _open == record.ago,
              onToggle: () {
                FeedbackScope.cue(context, cue: FeedbackCue.detent);
                setState(() => _open = _open == record.ago ? null : record.ago);
              },
              onEdit: () => unawaited(_edit(record)),
              onDeleteMetric: () => unawaited(_deleteMetric(record)),
              onDeleteDay: () => unawaited(_deleteDay(record)),
            ),
          ],
        ],
      ),
    ),
  );
}
