import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:inventory_app/config/photo_cache.dart';

void main() {
  /// A server that answers a request with [answer]. Returns its address.
  Future<String> serve(void Function(HttpResponse response) answer) async {
    final HttpServer server = await HttpServer.bind('localhost', 0);
    addTearDown(() => server.close(force: true));
    server.listen((HttpRequest request) => answer(request.response));
    return 'http://localhost:${server.port}/a/small';
  }

  const Duration patience = Duration(milliseconds: 300);

  test('gives up on a server that does not answer', () async {
    final String address = await serve((_) {});
    await expectLater(
      photoDownloads(patience: patience).get(address),
      throwsA(isA<TimeoutException>()),
    );
  });

  test('gives up on a file that stops halfway', () async {
    final String address = await serve((HttpResponse response) {
      response
        ..contentLength = 100
        ..add(<int>[1, 2, 3]);
      unawaited(response.flush());
    });
    final response = await photoDownloads(patience: patience).get(address);
    await expectLater(
      response.content.drain<void>(),
      throwsA(isA<TimeoutException>()),
    );
  });

  test('takes a file as it is', () async {
    final String address = await serve((HttpResponse response) {
      response
        ..headers.set('cache-control', 'max-age=1000')
        ..add(<int>[1, 2, 3]);
      unawaited(response.close());
    });
    final response = await photoDownloads(patience: patience).get(address);
    expect(response.statusCode, 200);
    expect(response.validTill.isAfter(DateTime.now()), isTrue);
    expect(await response.content.expand((List<int> b) => b).toList(), <int>[
      1,
      2,
      3,
    ]);
  });
}
