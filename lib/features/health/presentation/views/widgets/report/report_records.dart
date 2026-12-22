import 'package:flutter/material.dart';

import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../bloc/health_report_cubit.dart';
import 'report_record.dart';

class ReportRecords extends StatefulWidget {
  const ReportRecords({required this.state, super.key});

  final HealthReportState state;

  @override
  State<ReportRecords> createState() => _ReportRecordsState();
}

class _ReportRecordsState extends State<ReportRecords> {
  int? _open;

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
            ),
          ],
        ],
      ),
    ),
  );
}
