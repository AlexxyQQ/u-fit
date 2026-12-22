import 'dart:convert';
import 'dart:developer';

import 'package:flutter/widgets.dart';
import 'package:get_it/get_it.dart';
import 'package:ultima_companion/app/di/service_locator.dart';
import 'package:ultima_companion/core/services/watch_link/domain/watch_session.dart';
import 'package:ultima_companion/core/services/watch_link/domain/watch_traffic_log.dart';
import 'package:ultima_companion/core/services/watch_link/domain/watch_transport.dart';

import 'probe_app.dart';
import 'probe_catalog.dart';
import 'probe_monitor.dart';
import 'probe_runner.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final locator = GetIt.asNewInstance();
  await configureInjection(locator: locator);
  final session = locator<IWatchSession>();
  final monitor = ProbeMonitor(
    transport: locator<IWatchTransport>(),
    session: session,
    log: locator<IWatchTrafficLog>(),
  );
  final runner = ProbeRunner(
    monitor: monitor,
    steps: ProbeCatalog(locator: locator, monitor: monitor).steps,
  );
  registerExtension(
    'ext.probe.run',
    (method, parameters) async => ServiceExtensionResponse.result(
      await runner.run(name: parameters['step'] ?? ''),
    ),
  );
  registerExtension(
    'ext.probe.list',
    (method, parameters) async =>
        ServiceExtensionResponse.result(jsonEncode({'steps': runner.names})),
  );
  registerExtension(
    'ext.probe.status',
    (method, parameters) async =>
        ServiceExtensionResponse.result(jsonEncode(runner.status)),
  );
  monitor.say(text: 'probe ready; ${runner.names.length} steps');
  runApp(ProbeApp(runner: runner));
}
