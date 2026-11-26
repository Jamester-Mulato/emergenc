import 'dart:async';
import 'dart:convert';
import 'dart:io';

/// Triggers a Flutter hot reload through the Dart VM service.
///
/// Usage: dart tools/hot_reload.dart ws://127.0.0.1:PORT/TOKEN=/ws
Future<void> main(List<String> args) async {
  if (args.isEmpty) {
    stderr.writeln('Provide the VM service WebSocket URL.');
    exit(2);
  }

  final socket = await WebSocket.connect(args.first);
  var nextId = 1;
  final pending = <int, Completer<Map<String, dynamic>>>{};

  socket.listen(
    (dynamic raw) {
      final data = jsonDecode(raw as String) as Map<String, dynamic>;
      final id = data['id'];
      if (id is int) {
        pending.remove(id)?.complete(data);
      }
    },
    onDone: () => stderr.writeln('VM service closed the socket.'),
    onError: (Object e) => stderr.writeln('VM service socket error: $e'),
  );

  Future<Map<String, dynamic>> call(
    String method, [
    Map<String, dynamic>? params,
  ]) {
    final id = nextId++;
    final completer = Completer<Map<String, dynamic>>();
    pending[id] = completer;
    socket.add(
      jsonEncode({
        'jsonrpc': '2.0',
        'id': id,
        'method': method,
        'params': params ?? <String, dynamic>{},
      }),
    );
    return completer.future.timeout(const Duration(seconds: 60));
  }

  try {
    final vm = await call('getVM');
    final result = vm['result'] as Map<String, dynamic>?;
    final isolates =
        (result?['isolates'] as List<dynamic>?) ?? const <dynamic>[];
    if (isolates.isEmpty) {
      stderr.writeln('No isolates available.');
      exit(1);
    }
    final isolateId = ((isolates.first as Map<String, dynamic>)['id'] as String);

    final reload = await call('reloadSources', {
      'isolateId': isolateId,
      'pause': false,
      'force': false,
    });
    if (reload['error'] != null) {
      stdout.writeln('reload error: ${jsonEncode(reload['error'])}');
      exit(1);
    }
    stdout.writeln('reload: ${jsonEncode(reload['result'])}');

    final reassemble = await call('ext.flutter.reassemble', {
      'isolateId': isolateId,
    });
    if (reassemble['error'] != null) {
      stdout.writeln('reassemble error: ${jsonEncode(reassemble['error'])}');
      exit(1);
    }
    stdout.writeln('reassemble: ok');
  } catch (error) {
    stderr.writeln('hot reload failed: $error');
    exitCode = 1;
  } finally {
    await socket.close();
  }
}
