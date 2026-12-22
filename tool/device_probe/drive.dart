import 'dart:async';
import 'dart:convert';
import 'dart:io';

Future<void> main(List<String> arguments) async {
  if (arguments.length != 2) {
    stderr.writeln(
      'usage: dart tool/device_probe/drive.dart <vm-service-uri> '
      '<step | list | status>',
    );
    exitCode = 64;
    return;
  }
  final [address, step] = arguments;
  final uri = Uri.parse(address);
  final path = uri.path.endsWith('/ws')
      ? uri.path
      : '${uri.path.endsWith('/') ? uri.path : '${uri.path}/'}ws';
  final socket = await WebSocket.connect(
    uri
        .replace(
          scheme: uri.scheme == 'https' || uri.scheme == 'wss' ? 'wss' : 'ws',
          path: path,
        )
        .toString(),
  );
  final pending = <String, Completer<Map<String, Object?>>>{};
  var next = 0;
  socket.listen(
    (data) {
      final message = jsonDecode(data as String) as Map<String, Object?>;
      pending.remove(message['id'])?.complete(message);
    },
    onDone: () {
      for (final waiting in pending.values) {
        waiting.completeError(StateError('VM service closed'));
      }
    },
  );

  Future<Map<String, Object?>> call({
    required String method,
    Map<String, Object?> params = const {},
  }) async {
    final id = '${next++}';
    final reply = pending[id] = Completer<Map<String, Object?>>();
    socket.add(
      jsonEncode({
        'jsonrpc': '2.0',
        'id': id,
        'method': method,
        'params': params,
      }),
    );
    final message = await reply.future;
    if (message['error'] != null) {
      throw StateError(jsonEncode(message['error']));
    }
    return message['result']! as Map<String, Object?>;
  }

  try {
    final vm = await call(method: 'getVM');
    String? isolateId;
    for (final isolate in vm['isolates']! as List<Object?>) {
      final id = (isolate! as Map<String, Object?>)['id']! as String;
      final detail = await call(
        method: 'getIsolate',
        params: {'isolateId': id},
      );
      final extensions = detail['extensionRPCs'] as List<Object?>?;
      if (extensions?.contains('ext.probe.run') ?? false) {
        isolateId = id;
      }
    }
    if (isolateId == null) {
      stderr.writeln('The probe is not running on this VM service.');
      exitCode = 1;
      return;
    }
    final isStep = step != 'list' && step != 'status';
    final verdict = await call(
      method: isStep ? 'ext.probe.run' : 'ext.probe.$step',
      params: {'isolateId': isolateId, if (isStep) 'step': step},
    );
    stdout.writeln(jsonEncode(verdict..remove('type')));
  } finally {
    await socket.close();
  }
}
