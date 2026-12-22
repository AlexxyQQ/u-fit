import 'dart:async';
import 'dart:convert';

import 'package:ultima_companion/core/services/watch_link/domain/enums/watch_log_kind.dart';

import 'probe_monitor.dart';
import 'probe_step.dart';

class ProbeRunner {
  ProbeRunner({required ProbeMonitor monitor, required List<ProbeStep> steps})
    : _monitor = monitor,
      _steps = {for (final step in steps) step.name: step};

  static const Duration observation = Duration(seconds: 45);
  static const Duration _tick = Duration(milliseconds: 500);
  static const Duration _actionLimit = Duration(seconds: 150);

  final ProbeMonitor _monitor;
  final Map<String, ProbeStep> _steps;

  String? running;

  List<String> get names => _steps.keys.toList();

  Map<String, Object?> get status => {
    'running': running,
    'ready': _monitor.isReady,
    'drops': _monitor.drops.length,
    'aborted': _monitor.abortReason,
  };

  Future<String> run({required String name}) async {
    final step = _steps[name];
    final refusal = step == null
        ? 'unknown step'
        : running != null
        ? 'step $running is still running'
        : name != 'disconnect' && _monitor.isAborted
        ? 'aborted: ${_monitor.abortReason}; restart the probe'
        : step.needsReady && !_monitor.isReady
        ? 'watch is not ready; run connect'
        : null;
    if (step == null || refusal != null) {
      return _publish(verdict: {'step': name, 'refused': refusal});
    }
    running = name;
    try {
      return await _publish(verdict: await _measure(step: step));
    } finally {
      running = null;
    }
  }

  Future<Map<String, Object?>> _measure({required ProbeStep step}) async {
    _monitor.say(text: 'STEP ${step.name} start');
    var start = DateTime.now();
    var marked = false;
    Object? result;
    String? error;
    try {
      result = await step
          .action(
            markWrite: () {
              start = DateTime.now();
              marked = true;
            },
          )
          .timeout(_actionLimit);
    } on Object catch (e) {
      error = '$e';
      _monitor.say(text: 'STEP ${step.name} error $e');
    }
    final wrote = DateTime.now();
    final frames = [
      for (final entry in _monitor.traffic)
        if (marked &&
            entry.kind == WatchLogKind.sent &&
            !entry.at.isBefore(start))
          entry.text,
    ];
    if (step.observes && marked) {
      await _observe(start: start, wrote: wrote);
    }
    final drops = _monitor.drops.where((d) => d.isAfter(start)).toList();
    final first = drops.firstOrNull;
    final back = first == null ? null : _monitor.readyAfter(time: first);
    return {
      'step': step.name,
      'frames': frames,
      'dropped': first != null,
      'dropAfterMs': first?.difference(start).inMilliseconds,
      'reconnectedAfterMs': first == null
          ? null
          : back?.difference(first).inMilliseconds,
      'secondDrop': drops.length > 1,
      'watchAskedWeather': _monitor.traffic.any(
        (e) => e.at.isAfter(start) && e.text == 'fee3 fe ea 20 05 64',
      ),
      'writeSent': marked,
      'error': error,
      'result': result,
      'aborted': _monitor.abortReason,
    };
  }

  Future<void> _observe({
    required DateTime start,
    required DateTime wrote,
  }) async {
    while (!_monitor.isAborted) {
      final now = DateTime.now();
      final first = _monitor.drops
          .where((drop) => drop.isAfter(start))
          .firstOrNull;
      if (first == null) {
        if (now.difference(wrote) >= observation) {
          return;
        }
      } else {
        final back = _monitor.readyAfter(time: first);
        if (back != null && now.difference(back) >= observation) {
          return;
        }
      }
      await Future<void>.delayed(_tick);
    }
  }

  Future<String> _publish({required Map<String, Object?> verdict}) async {
    final line = jsonEncode(verdict, toEncodable: (value) => '$value');
    _monitor.say(text: 'VERDICT $line');
    return line;
  }
}
