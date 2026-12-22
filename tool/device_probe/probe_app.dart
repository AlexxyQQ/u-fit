// ignore_for_file: avoid_hardcoded_strings_in_widgets
import 'dart:async';

import 'package:flutter/material.dart';

import 'probe_runner.dart';

class ProbeApp extends StatefulWidget {
  const ProbeApp({required this.runner, super.key});

  final ProbeRunner runner;

  @override
  State<ProbeApp> createState() => _ProbeAppState();
}

class _ProbeAppState extends State<ProbeApp> {
  String _verdict = 'Keep this screen open. Start with connect.';
  late final Timer _refresh;

  @override
  void initState() {
    super.initState();
    _refresh = Timer.periodic(
      const Duration(seconds: 1),
      (_) => setState(() {}),
    );
  }

  @override
  void dispose() {
    _refresh.cancel();
    super.dispose();
  }

  Future<void> _run(String name) async {
    final verdict = await widget.runner.run(name: name);
    if (mounted) {
      setState(() => _verdict = verdict);
    }
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    home: Scaffold(
      appBar: AppBar(title: const Text('Watch device probe')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('${widget.runner.status}'),
          const SizedBox(height: 8),
          SelectableText(_verdict),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final name in widget.runner.names)
                OutlinedButton(
                  onPressed: widget.runner.running == null
                      ? () => unawaited(_run(name))
                      : null,
                  child: Text(name),
                ),
            ],
          ),
        ],
      ),
    ),
  );
}
