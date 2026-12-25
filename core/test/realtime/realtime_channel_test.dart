import 'dart:async';
import 'dart:io';

import 'package:core/core.dart';
import 'package:test/test.dart';

final class _RecordingReporter implements Reporter {
  final List<Object> errors = <Object>[];

  @override
  void log(
    AppLogLevel level,
    String event, {
    Map<String, Object?> context = const {},
  }) {}

  @override
  void recordError(
    Object error, {
    StackTrace? stackTrace,
    Map<String, Object?> context = const {},
  }) => errors.add(error);
}

/// Speaks just enough STOMP to accept logins and push messages.
final class _StompServer {
  _StompServer._(this._http) {
    _http.transform(WebSocketTransformer()).listen((WebSocket socket) {
      socket.listen((dynamic data) {
        final String frame = '$data';
        if (frame.trim().isEmpty) return;
        frames.add(frame);
        if (frame.startsWith('CONNECT') || frame.startsWith('STOMP')) {
          socket.add('CONNECTED\nversion:1.2\nheart-beat:0,0\n\n\x00');
        }
        if (frame.startsWith('SUBSCRIBE')) {
          final String id = RegExp(
            r'^id:(.*)$',
            multiLine: true,
          ).firstMatch(frame)!.group(1)!;
          _push = (String body) => socket.add(
            'MESSAGE\nsubscription:$id\nmessage-id:1\n'
            'content-type:application/json\n'
            'destination:/user/queue/orders\n\n$body\x00',
          );
          if (!subscribed.isCompleted) subscribed.complete();
        }
      });
    });
  }

  static Future<_StompServer> start() async =>
      _StompServer._(await HttpServer.bind(InternetAddress.loopbackIPv4, 0));

  final HttpServer _http;
  final List<String> frames = <String>[];
  final Completer<void> subscribed = Completer<void>();
  late void Function(String body) _push;

  Uri get url => Uri.parse('ws://127.0.0.1:${_http.port}');

  void push(String body) => _push(body);

  Future<void> close() => _http.close(force: true);
}

void main() {
  late _StompServer server;
  late _RecordingReporter reporter;
  late RealtimeChannel channel;

  setUp(() async {
    server = await _StompServer.start();
    reporter = _RecordingReporter();
    channel = RealtimeChannel(reporter: reporter);
  });
  tearDown(() async {
    await channel.stop();
    await server.close();
  });

  test('logs in with the token and listens to the own orders', () async {
    channel.start(url: server.url, token: 'access-1');
    await server.subscribed.future.timeout(const Duration(seconds: 5));

    expect(channel.isConnected, isTrue);
    expect(server.frames.first, contains('Authorization:Bearer access-1'));
    expect(server.frames.last, contains('destination:/user/queue/orders'));

    await channel.stop();
    expect(channel.isConnected, isFalse);
  });

  test('a broken message is reported and the next one still arrives', () async {
    channel.start(url: server.url, token: 'access-1');
    await server.subscribed.future.timeout(const Duration(seconds: 5));
    final Future<RealtimeHint> next = channel.hints.first;

    server
      ..push('not json')
      ..push('{"orderId":"o-1","status":"PAID"}');

    final RealtimeHint hint = await next.timeout(const Duration(seconds: 5));
    expect((hint as OrderStatusHint).orderId, 'o-1');
    expect(reporter.errors, hasLength(1));
  });
}
