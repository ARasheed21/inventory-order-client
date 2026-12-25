import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// One request as the fake backend saw it.
final class SeenRequest {
  const SeenRequest(
    this.method,
    this.path,
    this.authorization,
    this.body, [
    this.query = const {},
  ]);

  final String method;
  final String path;
  final String? authorization;
  final Map<String, dynamic> body;
  final Map<String, String> query;

  @override
  String toString() => '$method $path';
}

/// Answers of [FakeBackend]: a status with a JSON body, or a thrown error.
final class Reply {
  const Reply(this.status, [this.body, this.headers = const {}]);

  final int status;
  final Object? body;
  final Map<String, String> headers;
}

typedef Handler = FutureOr<Reply> Function(SeenRequest request);

/// In-memory HTTP adapter that records requests and answers per
/// `METHOD /path`, so tests go through the real Dio stack.
final class FakeBackend implements HttpClientAdapter {
  final Map<String, Handler> _handlers = {};
  final List<SeenRequest> requests = [];

  void on(String route, Handler handler) => _handlers[route] = handler;

  int count(String route) =>
      requests.where((SeenRequest r) => '$r' == route).length;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final List<int> bytes = <int>[
      if (requestStream != null)
        for (final Uint8List chunk in await requestStream.toList()) ...chunk,
    ];
    final SeenRequest request = SeenRequest(
      options.method,
      options.uri.path,
      options.headers['Authorization'] as String?,
      bytes.isEmpty
          ? const {}
          : jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>,
      options.uri.queryParameters,
    );
    requests.add(request);
    final Handler? handler = _handlers['$request'];
    if (handler == null) throw StateError('No fake answer for $request');
    final Reply reply = await handler(request);
    return ResponseBody.fromString(
      reply.body == null ? '' : jsonEncode(reply.body),
      reply.status,
      headers: <String, List<String>>{
        if (reply.body != null)
          Headers.contentTypeHeader: <String>[Headers.jsonContentType],
        for (final MapEntry<String, String> h in reply.headers.entries)
          h.key: <String>[h.value],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

/// The connection fails before any answer arrives.
Never offline() => throw DioException(
  requestOptions: RequestOptions(),
  type: DioExceptionType.connectionError,
);

Reply apiError(int status, String message) => Reply(status, <String, Object?>{
  'timestamp': '2026-12-25T18:47:31Z',
  'status': status,
  'error': 'error',
  'message': message,
  'path': '/api',
});
