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

final class _Credentials implements SessionCredentials {
  @override
  String? accessToken = 'access-1';
  int renewals = 0;

  @override
  int get loginNumber => 1;

  @override
  Future<String?> renewAccessToken() async {
    renewals++;
    return accessToken = 'access-${renewals + 1}';
  }
}

/// Speaks just enough STOMP to accept logins and push messages.
final class _StompServer {
  _StompServer._(this._http) {
    _http.transform(WebSocketTransformer()).listen((WebSocket socket) {
      final Map<String, String> topics = <String, String>{};
      sockets[socket] = topics;
      socket.listen((dynamic data) {
        final String frame = '$data';
        if (frame.trim().isEmpty) return;
        String? header(String name) => RegExp(
          '^$name:(.*)\$',
          multiLine: true,
        ).firstMatch(frame)?.group(1);
        if (frame.startsWith('CONNECT')) {
          final String token = header('Authorization')!;
          tokens.add(token.substring('Bearer '.length));
          if (tokens.last == refused) {
            socket.add('ERROR\nmessage:refused\n\n\x00');
            unawaited(socket.close());
          } else {
            socket.add('CONNECTED\nversion:1.2\nheart-beat:0,0\n\n\x00');
          }
        } else if (frame.startsWith('SUBSCRIBE')) {
          topics[header('id')!] = header('destination')!;
        } else if (frame.startsWith('UNSUBSCRIBE')) {
          topics.remove(header('id'));
        } else if (frame.startsWith('DISCONNECT')) {
          socket.add('RECEIPT\nreceipt-id:${header('receipt')}\n\n\x00');
        }
      }, onDone: () => sockets.remove(socket));
    });
  }

  static Future<_StompServer> start({int port = 0}) async =>
      _StompServer._(await HttpServer.bind(InternetAddress.loopbackIPv4, port));

  final HttpServer _http;
  final List<String> tokens = <String>[];
  final Map<WebSocket, Map<String, String>> sockets =
      <WebSocket, Map<String, String>>{};
  String? refused;

  Uri get url => Uri.parse('ws://127.0.0.1:${_http.port}');

  List<String> get destinations => <String>[
    for (final Map<String, String> topics in sockets.values) ...topics.values,
  ]..sort();

  void push(String destination, String body) {
    sockets.forEach((WebSocket socket, Map<String, String> topics) {
      topics.forEach((String id, String topic) {
        if (topic != destination) return;
        socket.add(
          'MESSAGE\nsubscription:$id\nmessage-id:1\n'
          'content-type:application/json\n'
          'destination:$destination\n\n$body\x00',
        );
      });
    });
  }

  Future<void> dropConnections() async {
    for (final WebSocket socket in sockets.keys.toList()) {
      await socket.close();
    }
  }

  Future<void> close() => _http.close(force: true);
}

void main() {
  late _StompServer server;
  late _RecordingReporter reporter;
  late _Credentials credentials;
  late RealtimeChannel channel;
  late List<String> seen;
  final List<StreamSubscription<OrderSignal>> watching =
      <StreamSubscription<OrderSignal>>[];

  setUp(() async {
    server = await _StompServer.start();
    reporter = _RecordingReporter();
    credentials = _Credentials();
    channel = RealtimeChannel(
      url: server.url,
      credentials: credentials,
      reporter: reporter,
      retryDelay: const Duration(milliseconds: 10),
    );
    seen = <String>[];
  });
  tearDown(() async {
    for (final StreamSubscription<OrderSignal> watcher in watching) {
      await watcher.cancel();
    }
    watching.clear();
    await server.close();
  });

  Future<void> until(bool Function() done) async {
    final DateTime end = DateTime.now().add(const Duration(seconds: 5));
    while (!done()) {
      if (DateTime.now().isAfter(end)) fail('timed out, seen: $seen');
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
  }

  StreamSubscription<OrderSignal> watch([String? orderId]) {
    final StreamSubscription<OrderSignal> watcher = channel
        .watch(orderId: orderId)
        .listen(
          (OrderSignal signal) => seen.add(switch (signal) {
            OrderFeedConnected() => 'connected',
            OrderHint() => '${signal.orderId} ${signal.event.name}',
          }),
        );
    watching.add(watcher);
    return watcher;
  }

  const String all = '/user/queue/orders';

  test('is closed until someone watches, and after the last one', () async {
    await pumpEventQueue();
    expect(server.tokens, isEmpty);

    final StreamSubscription<OrderSignal> watcher = watch('o-1');
    await until(() => server.destinations.length == 2);
    expect(server.tokens, <String>['access-1']);
    expect(server.destinations, <String>['/topic/orders/o-1', all]);
    expect(seen, <String>['connected']);

    await watcher.cancel();
    expect(channel.isConnected, isFalse);
    await until(() => server.sockets.isEmpty);
  });

  test('reports what happens to the watched order only', () async {
    watch('o-1');
    await until(() => server.destinations.length == 2);
    server
      ..push(all, '{"orderId":"o-2","status":"RESERVATION_EXPIRED"}')
      ..push(all, '{"orderId":"o-1","status":"PAYMENT_FAILED"}')
      ..push('/topic/orders/o-1', '{"orderId":"o-1","status":"PAID"}');
    await until(() => seen.length == 3);
    expect(seen, <String>['connected', 'o-1 paymentFailed', 'o-1 paid']);
  });

  test('shares one connection', () async {
    final StreamSubscription<OrderSignal> first = watch('o-1');
    await until(() => server.destinations.length == 2);
    watch('o-2');
    await until(() => server.destinations.length == 3);
    expect(seen, <String>['connected', 'connected']);

    await first.cancel();
    await until(() => server.destinations.length == 2);
    expect(server.destinations, <String>['/topic/orders/o-2', all]);
    expect(server.tokens, hasLength(1));
  });

  test('comes back after a lost connection and says so', () async {
    watch('o-1');
    await until(() => server.destinations.length == 2);
    await server.dropConnections();
    await until(() => seen.length == 2);
    await until(() => server.destinations.length == 2);
    expect(seen, <String>['connected', 'connected']);
    expect(credentials.renewals, 0);
  });

  test('renews a refused login before it tries again', () async {
    server.refused = 'access-1';
    watch('o-1');
    await until(() => seen.isNotEmpty);
    expect(server.tokens, <String>['access-1', 'access-2']);
    expect(credentials.renewals, 1);
  });

  test('uses a login that something else renewed', () async {
    watch('o-1');
    await until(() => seen.length == 1);
    server.refused = 'access-1';
    credentials.accessToken = 'access-9';
    await server.dropConnections();
    await until(() => seen.length == 2);
    expect(server.tokens.last, 'access-9');
    expect(credentials.renewals, 0);
  });

  test('keeps trying while the server is away', () async {
    final Uri url = server.url;
    await server.close();
    channel = RealtimeChannel(
      url: url,
      credentials: credentials,
      reporter: reporter,
      retryDelay: const Duration(milliseconds: 10),
    );
    watch('o-1');
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(channel.isConnected, isFalse);
    server = await _StompServer.start(port: url.port);
    await until(() => seen.isNotEmpty);
    expect(seen, <String>['connected']);
  });

  test('a broken message is reported and the next one still arrives', () async {
    watch();
    await until(() => server.destinations.isNotEmpty);
    server
      ..push(all, 'not json')
      ..push(all, '{"orderId":"o-1","status":"PAID"}');
    await until(() => seen.length == 2);
    expect(seen.last, 'o-1 paid');
    expect(reporter.errors, hasLength(1));
  });
}
