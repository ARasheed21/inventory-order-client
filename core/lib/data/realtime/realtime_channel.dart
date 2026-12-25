import 'dart:async';
import 'dart:math';

import 'package:stomp_dart_client/stomp_dart_client.dart';

import '../../domain/repositories/order_feed.dart';
import '../../infrastructure/observability/reporter.dart';
import '../network/api_http_client.dart';
import 'hint.dart';

/// The live connection to the server, STOMP over a WebSocket (FR-007).
///
/// - It is open while someone watches, and carries the access token.
/// - After a lost connection it tries again, waiting longer each time.
/// - When the server refuses the token, it is renewed first, shared with the
///   HTTP requests.
final class RealtimeChannel implements OrderFeed {
  RealtimeChannel({
    required Uri url,
    required SessionCredentials credentials,
    Reporter reporter = const ConsoleReporter(),
    Duration retryDelay = const Duration(seconds: 1),
  }) : _url = url,
       _credentials = credentials,
       _reporter = reporter,
       _retryDelay = retryDelay;

  final Uri _url;
  final SessionCredentials _credentials;
  final Reporter _reporter;

  /// The first wait after a lost connection; it doubles up to a minute.
  final Duration _retryDelay;

  static const Duration _longestDelay = Duration(minutes: 1);

  final StreamController<OrderSignal> _signals =
      StreamController<OrderSignal>.broadcast(sync: true);

  /// How many watch each order; the key `null` stands for all orders.
  final Map<String?, int> _watchers = <String?, int>{};
  final Map<String, StompUnsubscribe> _topics = <String, StompUnsubscribe>{};

  /// The connection in use or being made. Callbacks of older ones are ignored.
  Object? _attempt;
  StompClient? _client;
  bool _connected = false;
  Timer? _retry;
  int _failures = 0;
  String? _refusedToken;

  bool get isConnected => _connected;

  @override
  Stream<OrderSignal> watch({String? orderId}) {
    late final StreamController<OrderSignal> out;
    StreamSubscription<OrderSignal>? signals;
    out = StreamController<OrderSignal>(
      onListen: () {
        signals = _signals.stream
            .where(
              (OrderSignal s) =>
                  s is! OrderHint || orderId == null || s.orderId == orderId,
            )
            .listen(out.add);
        _add(orderId);
        if (_connected) out.add(const OrderFeedConnected());
      },
      onCancel: () {
        unawaited(signals?.cancel());
        _remove(orderId);
      },
    );
    return out.stream;
  }

  void _add(String? orderId) {
    final bool isFirst = _watchers.isEmpty;
    _watchers.update(orderId, (int n) => n + 1, ifAbsent: () => 1);
    if (isFirst) {
      _failures = 0;
      unawaited(_connect());
    } else if (_connected && orderId != null) {
      _subscribeTo(orderId);
    }
  }

  void _remove(String? orderId) {
    final int left = _watchers[orderId]! - 1;
    if (left > 0) {
      _watchers[orderId] = left;
      return;
    }
    _watchers.remove(orderId);
    if (_watchers.isEmpty) {
      _disconnect();
    } else {
      _topics.remove(orderId)?.call();
    }
  }

  void _disconnect() {
    _attempt = null;
    _retry?.cancel();
    _connected = false;
    _topics.clear();
    final StompClient? client = _client;
    _client = null;
    client?.deactivate();
  }

  Future<void> _connect() async {
    final Object attempt = _attempt = Object();
    String? token;
    try {
      token = _credentials.accessToken;
      if (token != null && token == _refusedToken) {
        token = await _credentials.renewAccessToken();
      }
    } on Object catch (error) {
      _log('realtime.renewal_failed', error);
      token = null;
    }
    if (!identical(_attempt, attempt)) return;
    if (token == null) return _lost(attempt);

    _client = StompClient(
      config: StompConfig(
        url: _url.toString(),
        stompConnectHeaders: <String, String>{'Authorization': 'Bearer $token'},
        // Each connection may need another token, so this class reconnects.
        reconnectDelay: Duration.zero,
        connectionTimeout: const Duration(seconds: 10),
        // Notices a connection that died without a word.
        pingInterval: const Duration(seconds: 20),
        onConnect: (_) => _onConnected(attempt),
        onStompError: (StompFrame frame) {
          if (!identical(_attempt, attempt)) return;
          _log('realtime.refused', frame.headers['message']);
          if (!_connected) _refusedToken = token;
          _lost(attempt);
        },
        onWebSocketError: (Object? error) {
          if (!identical(_attempt, attempt)) return;
          _log('realtime.socket_error', error);
          _lost(attempt);
        },
        onWebSocketDone: () => _lost(attempt),
      ),
    )..activate();
  }

  void _onConnected(Object attempt) {
    if (!identical(_attempt, attempt)) return;
    _connected = true;
    _failures = 0;
    _client!.subscribe(destination: '/user/queue/orders', callback: _onMessage);
    _watchers.keys.nonNulls.forEach(_subscribeTo);
    _signals.add(const OrderFeedConnected());
  }

  void _subscribeTo(String orderId) => _topics.putIfAbsent(
    orderId,
    () => _client!.subscribe(
      destination: '/topic/orders/$orderId',
      callback: _onMessage,
    ),
  );

  void _lost(Object attempt) {
    if (!identical(_attempt, attempt)) return;
    _disconnect();
    final Duration delay = _retryDelay * pow(2, min(_failures++, 6)).toInt();
    _retry = Timer(
      delay > _longestDelay ? _longestDelay : delay,
      () => unawaited(_connect()),
    );
  }

  void _onMessage(StompFrame frame) {
    final String? body = frame.body;
    if (body == null || body.isEmpty) return;
    try {
      _signals.add(decodeHint(body));
    } on MalformedHintException catch (e) {
      // Malformed messages never crash the app nor reach screens raw.
      _reporter.recordError(describeMalformation(e));
    }
  }

  void _log(String event, Object? detail) => _reporter.log(
    AppLogLevel.warning,
    event,
    context: <String, Object?>{'detail': '$detail'},
  );
}
